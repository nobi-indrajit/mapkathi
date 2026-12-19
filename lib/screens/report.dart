import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n.dart';
import '../models.dart';
import '../store.dart';
import '../widgets.dart';

String buildParentReport(Student s, String batchName, L l) {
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
      ? 'আসসালামু আলাইকুম। ${s.name}-এর পড়াশোনা ও ক্লাসের আচরণ নিয়ে সংক্ষেপে জানাচ্ছি।'
      : 'Assalamu alaikum. Here is a short update on ${s.name}’s studies and behaviour in class.');
  b.writeln();

  final strongSubjects =
      s.subjects.where((x) => x.strength >= 4).map((x) => x.name).toList();
  final strongTopics = s.strongTopics.map((t) => t.name).toList();
  b.writeln(bn ? 'ভালো দিক:' : 'Doing well:');
  if (strongSubjects.isNotEmpty) {
    b.writeln(bn
        ? '• ${strongSubjects.join(', ')} বিষয়েও বেশ ভালো করছে।'
        : '• Comfortable with ${strongSubjects.join(', ')}.');
  }
  if (strongTopics.isNotEmpty) {
    b.writeln(bn
        ? '• ${strongTopics.take(4).join(', ')} — এই টপিকগুলোতে আত্মবিশ্বাস ভালো।'
        : '• Confident on ${strongTopics.take(4).join(', ')}.');
  }
  if (s.behaviour.isNotEmpty) {
    final recent = s.recentBehaviour;
    final good = recent.where((e) => e.mean >= 4).length;
    if (good > 0) {
      b.writeln(bn
          ? '• শেষ ${l.n(recent.length)} ক্লাসের মধ্যে ${l.n(good)} দিনে আচরণ খুব ভালো ছিল।'
          : '• Behave very well in $good of the last ${recent.length} classes.');
    }
  }
  if (strongSubjects.isEmpty && strongTopics.isEmpty && s.behaviour.isEmpty) {
    b.writeln(bn
        ? '• এখনও বিস্তারিত তথ্য যোগ করা হয়নি, তাই এখানে কিছু লেখা যাচ্ছে না।'
        : '• Not enough recorded yet to say anything here.');
  }
  b.writeln();

  b.writeln(bn ? 'আরও মনোযোগ দরকার:' : 'Needs more attention:');
  final weakSubjects =
      s.subjects.where((x) => x.strength <= 2).map((x) => x.name).toList();
  if (weakSubjects.isNotEmpty) {
    b.writeln(bn
        ? '• ${weakSubjects.join(', ')} বিষয়ে একটু বেশি সময় দিতে হবে।'
        : '• ${weakSubjects.join(', ')} needs a little more time.');
  }
  if (s.weakTopics.isNotEmpty) {
    final names = s.weakTopics.take(4).map((t) => t.name).join(', ');
    b.writeln(bn
        ? '• $names — এখানে বারবার আটকে যাচ্ছে।'
        : '• Keeps getting stuck on $names.');
  }
  if (s.behaviour.isNotEmpty) {
    final recent = s.recentBehaviour;
    final punctual =
        recent.map((e) => e.punctuality).reduce((a, c) => a + c) / recent.length;
    final homework =
        recent.map((e) => e.homework).reduce((a, c) => a + c) / recent.length;
    final discipline =
        recent.map((e) => e.discipline).reduce((a, c) => a + c) / recent.length;
    if (punctual < 3.5) {
      b.writeln(bn
          ? '• ক্লাসে সময়মতো আসার দিকে নজর দিতে হবে।'
          : '• Arriving on time needs attention.');
    }
    if (homework < 3.5) {
      b.writeln(bn
          ? '• বাড়ির কাজ নিয়মিত জমা দেওয়ার অভ্যাস গড়ে তুলতে হবে।'
          : '• Homework needs to become a regular habit.');
    }
    if (discipline < 3.5) {
      b.writeln(bn
          ? '• ক্লাসে মনোযোগ ধরে রাখতে একটু সাহায্য দরকার।'
          : '• A little help holding attention in class would go a long way.');
    }
  }
  if (weakSubjects.isEmpty && s.weakTopics.isEmpty) {
    b.writeln(bn
        ? '• বিশেষ কোনো দুর্বলতা এখন ধরা পড়েনি।'
        : '• No particular weak spot has shown up yet.');
  }
  b.writeln();

  if (s.behaviour.isNotEmpty) {
    final recent = s.recentBehaviour;
    double avg(int Function(BehaviourEntry) pick) =>
        recent.map(pick).reduce((a, c) => a + c) / recent.length;
    b.writeln(bn
        ? 'আচরণ (শেষ ${l.n(recent.length)} ক্লাসের গড়, ৫-এ):'
        : 'Behaviour (average of the last ${recent.length} classes, out of 5):');
    b.writeln('• ${l.punctuality}: ${l.fixed(avg((e) => e.punctuality))}');
    b.writeln('• ${l.attention}: ${l.fixed(avg((e) => e.attention))}');
    b.writeln('• ${l.homework}: ${l.fixed(avg((e) => e.homework))}');
    b.writeln('• ${l.discipline}: ${l.fixed(avg((e) => e.discipline))}');
    b.writeln();
  }

  if (bn) {
    b.writeln('সামগ্রিক: ${s.attention >= 55
        ? 'এখন ${s.name}-এর দিকে একটু বেশি নজর দেওয়া দরকার।'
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
  return b.toString();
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

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final l = store.l;
    final student = store.students.where((e) => e.id == widget.studentId).firstOrNull;
    if (_controller == null || _builtFor != l.lang) {
      _controller?.dispose();
      _controller = TextEditingController(
        text: student == null ? '' : buildParentReport(student, store.batchName(student.batchId, l), l),
      );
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
                  onPressed: () => Share.share(_controller!.text),
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: Text(l.share),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
