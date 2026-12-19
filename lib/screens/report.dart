import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n.dart';
import '../models.dart';
import '../store.dart';
import '../tokens.dart';
import '../widgets.dart';

/// How much of the record goes into the report. A parent reading on WhatsApp
/// gets three points; a longer version is there when he wants to say more.
enum ReportLength { short, medium, full }

int _cap(ReportLength length) => switch (length) {
      ReportLength.short => 3,
      ReportLength.medium => 5,
      ReportLength.full => 99,
    };

String buildParentReport(Student s, String batchName, L l,
    {ReportLength length = ReportLength.medium}) {
  final cap = _cap(length);
  final b = StringBuffer();
  final bn = l.isBn;
  b.writeln(bn
      ? '${s.name} — অভিভাবককে জানানো হচ্ছে'
      : '${s.name} — a short note for the parent');
  final meta = <String>[
    if (s.className.isNotEmpty) '${l.className}: ${s.className}',
    '${l.batch}: $batchName',
    '${bn ? 'তারিখ' : 'Date'}: ${l.date(DateTime.now())}',
  ];
  b.writeln(meta.join('  |  '));
  b.writeln();
  b.writeln(bn
      ? 'নমস্কার। ${bnGenitive(s.name)} পড়াশোনা ও ক্লাসের আচরণ নিয়ে সংক্ষেপে জানাচ্ছি।'
      : 'Namaskar. Here is a short update on ${s.name}’s studies and behaviour in class.');
  b.writeln();

  final strongSubjects =
      s.subjects.where((x) => x.strength >= 4).map((x) => x.name).take(cap).toList();
  final strongTopics = s.strongTopics.map((t) => t.name).take(cap).toList();
  // Only classes that were actually rated. An absence day, and a day the
  // register saved with attendance only, carry no rating: they are not
  // evidence of good behaviour and must never be counted as a zero.
  final rated = s.presentBehaviour.where((e) => e.hasRating).toList();
  final window = s.behaviourSorted.take(5).toList();
  final absences = window.where((e) => !e.present).length;

  final good = <String>[];
  if (strongSubjects.isNotEmpty) {
    good.add(bn
        ? '• ${strongSubjects.join(', ')} বিষয়ে বেশ ভালো করছে।'
        : '• Comfortable with ${strongSubjects.join(', ')}.');
  }
  if (strongTopics.isNotEmpty) {
    good.add(bn
        ? '• ${strongTopics.join(', ')} — এই টপিকগুলোতে আত্মবিশ্বাস ভালো।'
        : '• Confident on ${strongTopics.join(', ')}.');
  }
  if (rated.isNotEmpty) {
    final veryGood = rated.where((e) => (e.rating ?? 0) >= 4).length;
    if (veryGood > 0) {
      good.add(bn
          ? (rated.length == 1
              ? '• গত ক্লাসে আচরণ খুব ভালো ছিল।'
              : '• শেষ ${l.n(rated.length)} ক্লাসের মধ্যে ${l.n(veryGood)} দিনে আচরণ খুব ভালো ছিল।')
          : (rated.length == 1
              ? '• Behaviour in the last class was very good.'
              : '• Behaviour was very good in $veryGood of the last ${rated.length} classes.'));
    }
  }

  final attention = <String>[];
  final weakSubjects =
      s.subjects.where((x) => x.strength <= 2).map((x) => x.name).take(cap).toList();
  if (weakSubjects.isNotEmpty) {
    attention.add(bn
        ? '• ${weakSubjects.join(', ')} বিষয়ে একটু বেশি সময় দিতে হবে।'
        : '• ${weakSubjects.join(', ')} ${weakSubjects.length == 1 ? 'needs' : 'need'} a little more time.');
  }
  if (s.weakTopics.isNotEmpty) {
    final names = s.weakTopics.take(cap).map((t) => t.name).join(', ');
    attention.add(bn
        ? '• $names — এখানে বারবার আটকে যাচ্ছে।'
        : '• Keeps getting stuck on $names.');
  }
  // A line about one aspect is only honest when he rated that aspect, and the
  // average is over the days that carry it, never over days that do not.
  double? avgDimension(int Function(BehaviourEntry) pick) {
    final values = rated.map(pick).where((v) => v > 0).toList();
    if (values.isEmpty) return null;
    return values.reduce((a, c) => a + c) / values.length;
  }

  final punctualAvg = avgDimension((e) => e.punctuality);
  final homeworkAvg = avgDimension((e) => e.homework);
  final disciplineAvg = avgDimension((e) => e.discipline);
  if (punctualAvg != null && punctualAvg < 3.5) {
    attention.add(bn
        ? '• ক্লাসে সময়মতো আসার দিকে নজর দিতে হবে।'
        : '• Arriving on time needs attention.');
  }
  if (homeworkAvg != null && homeworkAvg < 3.5) {
    attention.add(bn
        ? '• বাড়ির কাজ নিয়মিত জমা দেওয়ার অভ্যাস গড়ে তুলতে হবে।'
        : '• Homework needs to become a regular habit.');
  }
  if (disciplineAvg != null && disciplineAvg < 3.5) {
    attention.add(bn
        ? '• ক্লাসে মনোযোগ ধরে রাখতে একটু সাহায্য দরকার।'
        : '• A little help holding attention in class would go a long way.');
  }
  // With only the register's single rating there is no aspect to name, so a
  // low overall rating is said plainly instead of being split into four.
  final overallOnly = rated.where((e) => !e.hasDimensions).toList();
  if (overallOnly.isNotEmpty) {
    final overallAvg =
        overallOnly.fold<double>(0, (a, e) => a + e.overall) / overallOnly.length;
    if (overallAvg < 3.0) {
      attention.add(bn
          ? '• ক্লাসে আচরণ নিয়ে নিয়মিত খেয়াল রাখতে হবে।'
          : '• Behaviour in class needs regular attention.');
    }
  }
  // "Nothing weak" is a claim about subjects, so it needs at least one topic.
  // A behaviour rating alone says nothing about what he is shaky in.
  if (attention.isEmpty && s.allTopics.isNotEmpty) {
    attention.add(bn
        ? '• বিশেষ কোনো দুর্বলতা এখন ধরা পড়েনি।'
        : '• No particular weak spot has shown up yet.');
  }

  // The behaviour part states what happened, then what it scored. An absence is
  // a fact, not a judgement, so it sits here rather than under "needs attention".
  final behaviour = <String>[];
  if (absences > 0) {
    // A count tells a parent how many; the dates tell them which days, which is
    // what they actually want. Short form, the same as every other date in a
    // report, and never more than three plus the rest counted.
    final absentDays = window.where((e) => !e.present).map((e) => e.date).toList();
    final shownDays = absentDays.take(3).map(l.dayMonth).toList();
    final rest = absentDays.length - shownDays.length;
    final joined = shownDays.length == 1
        ? shownDays.first
        : '${shownDays.sublist(0, shownDays.length - 1).join(', ')}${bn ? ' ও ' : ' and '}${shownDays.last}';
    // A heading of its own, so the absence never reads as another item under
    // "needs more attention".
    behaviour.add(bn ? 'উপস্থিতি:' : 'Attendance:');
    if (bn) {
      behaviour.add(rest > 0
          ? '• $joined তারিখে ক্লাসে উপস্থিত ছিলেন না, আরও ${l.n(rest)} দিন অনুপস্থিত ছিলেন।'
          : '• $joined তারিখে ক্লাসে উপস্থিত ছিলেন না।');
    } else {
      behaviour.add(rest > 0
          ? '• Was not present on $joined, and absent on $rest more ${rest == 1 ? 'day' : 'days'}.'
          : '• Was not present on $joined.');
    }
  }
  if (rated.isEmpty) {
    // A paragraph gap, so the absence fact does not run into this sentence.
    if (behaviour.isNotEmpty) behaviour.add('');
    behaviour.add(bn
        ? 'ক্লাসের আচরণের রেটিং এখনও লেখা হয়নি, তাই আচরণের স্কোর দেওয়া যাচ্ছে না।'
        : 'Class behaviour has not been rated yet, so there is no behaviour score to give.');
  } else {
    if (behaviour.isNotEmpty) behaviour.add('');
    behaviour.add(bn
        ? (rated.length == 1
            ? 'আচরণ (গত ক্লাসের স্কোর, ৫-এ):'
            : 'আচরণ (শেষ ${l.n(rated.length)} ক্লাসের গড়, ৫-এ):')
        : (rated.length == 1
            ? 'Behaviour (last class, out of 5):'
            : 'Behaviour (average of the last ${rated.length} classes, out of 5):'));
    // The four aspect lines appear only when he rated the four aspects. A
    // report built on the register's single rating says that one number, so it
    // never claims four scores it does not have.
    if (punctualAvg != null) {
      behaviour.add('• ${l.punctuality}: ${l.fixed(punctualAvg)}');
    }
    if (avgDimension((e) => e.attention) != null) {
      behaviour.add(
          '• ${l.attention}: ${l.fixed(avgDimension((e) => e.attention)!)}');
    }
    if (homeworkAvg != null) {
      behaviour.add('• ${l.homework}: ${l.fixed(homeworkAvg)}');
    }
    if (disciplineAvg != null) {
      behaviour.add('• ${l.discipline}: ${l.fixed(disciplineAvg)}');
    }
    if (overallOnly.isNotEmpty) {
      final overallAvg =
          overallOnly.fold<double>(0, (a, e) => a + e.overall) / overallOnly.length;
      behaviour.add('• ${l.overallBehaviour}: ${l.fixed(overallAvg)}');
    }
  }

  // A heading with nothing under it reads as a broken screen, so a section only
  // appears when it has something to say.
  if (good.isNotEmpty) {
    b.writeln(bn ? 'ভালো দিক:' : 'Doing well:');
    good.forEach(b.writeln);
    b.writeln();
  }
  if (attention.isNotEmpty) {
    b.writeln(bn ? 'আরও মনোযোগ দরকার:' : 'Needs more attention:');
    attention.forEach(b.writeln);
    b.writeln();
  }
  if (behaviour.isNotEmpty) {
    behaviour.forEach(b.writeln);
    b.writeln();
  }
  if (good.isEmpty && attention.isEmpty && behaviour.isEmpty) {
    b.writeln(bn
        ? 'এখনও বিস্তারিত তথ্য যোগ করা হয়নি, তাই এখানে কিছু লেখা যাচ্ছে না।'
        : 'Not enough recorded yet to say anything here.');
    b.writeln();
  }

  // The summary only ever says what the record can support. With no rated
  // class and no topic there is nothing to sum up; with absences only, the
  // behaviour part above has already said the rating is missing, so a summary
  // here would only repeat it.
  // Attendance alone is not progress. A summary that says "going well" needs a
  // rating or a topic behind it, or it is the app guessing on his behalf.
  if (rated.isNotEmpty || s.allTopics.isNotEmpty) {
    if (bn) {
      b.writeln('সামগ্রিক: ${s.attention >= 55
          ? 'এখন ${bnGenitive(s.name)} দিকে একটু বেশি নজর দেওয়া দরকার।'
          : s.attention >= 30
              ? 'সাধারণভাবে ভালো চলছে, তবে নিয়মিত খেয়াল রাখা দরকার।'
              : 'ভালোভাবে এগোচ্ছে।'}');
    } else {
      b.writeln('Overall: ${s.attention >= 55
          ? '${s.name} would benefit from a little extra attention right now.'
          : s.attention >= 30
              ? 'Going reasonably well, but worth keeping an eye on.'
              : 'Making good progress.'}');
    }
  } else if (s.behaviour.isEmpty) {
    b.writeln(bn
        ? 'সামগ্রিক: এখনও ক্লাসের আচরণ বা টপিক নিয়ে কিছু লেখা হয়নি, তাই সামগ্রিক মন্তব্য দেওয়া যাচ্ছে না।'
        : 'Overall: nothing has been recorded about class behaviour or topics yet, so there is no overall comment to give.');
  }

  final notes = s.notesSorted;
  if (notes.isNotEmpty) {
    b.writeln();
    b.writeln('${bn ? 'মন্তব্য' : 'Comment'}: ${notes.first.text}');
  }
  b.writeln();
  b.writeln(bn
      ? 'কোনো কিছু নিয়ে কথা বলতে চাইলে নির্দ্বিধায় জানাবেন।'
      : 'Please do get in touch if you would like to talk about any of this.');
  b.writeln(bn ? '— মাপকাঠি' : '— Mapkathi');
  // A dropped section leaves its blank line behind, which reads as something
  // that failed to load. Keep one blank line between what is there.
  final text = b.toString().replaceAll(RegExp(r'\n{3,}'), '\n\n').trimRight();
  return '$text\n';
}

class ReportScreen extends StatefulWidget {
  final String studentId;

  const ReportScreen({super.key, required this.studentId});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  TextEditingController? _controller;
  AppLang? _builtFor;
  ReportLength _length = ReportLength.medium;
  /// The generated text as it was last built, so we can tell his edits apart
  /// from ours. If he has typed and then changes the length, we keep his words
  /// in _edited and offer them back instead of dropping them quietly.
  String _generated = '';
  String? _edited;
  /// The day the current text speaks about - set when the text is built, not
  /// when it is sent, so a report written at 11:58pm and sent after midnight
  /// still says which day it covered.
  DateTime _generatedFor = DateTime.now();

  String _generate(AppStore store, Student? student) => student == null
      ? ''
      : buildParentReport(
          student, store.batchName(student.batchId, store.l), store.l,
          length: _length);

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  /// Opens WhatsApp with the report already in the message box, addressed to
  /// the guardian's number when one is saved.
  Future<void> _sendWhatsApp(AppStore store, Student student) async {
    var digits = student.guardianPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length == 10) digits = '91$digits';
    final text = Uri.encodeComponent(_controller!.text);
    final uri = Uri.parse(digits.isEmpty
        ? 'https://wa.me/?text=$text'
        : 'https://wa.me/$digits?text=$text');
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AppScope.of(context).l.whatsappFailed)));
    }
    if (opened) {
      await store.logReportSend(
          studentId: student.id, forDate: _generatedFor, phone: digits);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final l = store.l;
    final student = store.students.where((e) => e.id == widget.studentId).firstOrNull;
    if (_controller == null || _builtFor != l.lang) {
      _controller?.dispose();
      _generated = _generate(store, student);
      _generatedFor = DateTime.now();
      _controller = TextEditingController(text: _generated);
      _edited = null;
      _builtFor = l.lang;
    }
    return Scaffold(
      appBar: AppBar(title: Text(l.report)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(l.reportHint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 12),
          SegmentedButton<ReportLength>(
            segments: [
              ButtonSegment(value: ReportLength.short, label: Text(l.reportShort)),
              ButtonSegment(value: ReportLength.medium, label: Text(l.reportMedium)),
              ButtonSegment(value: ReportLength.full, label: Text(l.reportFull)),
            ],
            selected: {_length},
            showSelectedIcon: false,
            onSelectionChanged: (v) => setState(() {
              final current = _controller!.text;
              if (current.trim() != _generated.trim()) _edited = current;
              _length = v.first;
              _generated = _generate(store, student);
              _generatedFor = DateTime.now();
              _controller!.text = _generated;
            }),
          ),
          if (_edited != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                borderRadius: BorderRadius.circular(R.sm),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(l.reportRebuilt,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant)),
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      _controller!.text = _edited!;
                      _generated = _edited!;
                      _edited = null;
                    }),
                    child: Text(l.bringEditsBack),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          SoftCard(
            padding: const EdgeInsets.all(14),
            child: TextField(
              controller: _controller,
              maxLines: null,
              minLines: 14,
              decoration: const InputDecoration(border: InputBorder.none, filled: false),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: _controller!.text));
                    if (student != null) {
                      await store.logReportSend(
                          studentId: student.id, forDate: _generatedFor);
                    }
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(l.copied)));
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: Text(l.copy),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () async {
                    final result = await Share.share(_controller!.text);
                    if (student != null &&
                        result.status != ShareResultStatus.dismissed) {
                      await store.logReportSend(
                          studentId: student.id, forDate: _generatedFor);
                    }
                  },
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: Text(l.share),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: student == null ? null : () => _sendWhatsApp(store, student),
              icon: const Icon(Icons.chat_rounded, size: 18),
              label: Text(l.sendWhatsApp),
            ),
          ),
        ],
      ),
    );
  }
}
