import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../models.dart';
import '../store.dart';
import '../widgets.dart';

String buildParentReport(Student s, String batchName) {
  final b = StringBuffer();
  b.writeln('${s.name} — অভিভাবককে জানানো হচ্ছে');
  final meta = <String>[
    if (s.className.isNotEmpty) 'শ্রেণি: ${s.className}',
    'ব্যাচ: $batchName',
    'তারিখ: ${bengaliDate(DateTime.now())}',
  ];
  b.writeln(meta.join('  |  '));
  b.writeln();
  b.writeln('আসসালামু আলাইকুম। ${s.name}-এর পড়াশোনা ও ক্লাসের আচরণ নিয়ে সংক্ষেপে জানাচ্ছি।');
  b.writeln();

  final strongSubjects = s.subjects.where((x) => x.strength >= 4).map((x) => x.name).toList();
  final strongTopics = s.strongTopics.map((t) => t.name).toList();
  b.writeln('ভালো দিক:');
  if (strongSubjects.isNotEmpty) {
    b.writeln('• ${strongSubjects.join(', ')} বিষয়ে ও বেশ ভালো করছে।');
  }
  if (strongTopics.isNotEmpty) {
    b.writeln('• ${strongTopics.take(4).join(', ')} — এই টপিকগুলোতে আত্মবিশ্বাস ভালো।');
  }
  if (s.behaviour.isNotEmpty) {
    final recent = s.recentBehaviour;
    final good = recent.where((e) => e.mean >= 4).length;
    if (good > 0) {
      b.writeln('• শেষ ${recent.length} ক্লাসের মধ্যে $good দিনে আচরণ খুব ভালো ছিল।');
    }
  }
  if (strongSubjects.isEmpty && strongTopics.isEmpty && s.behaviour.isEmpty) {
    b.writeln('• এখনও বিস্তারিত তথ্য যোগ করা হয়নি, তাই এখানে কিছু লেখা যাচ্ছে না।');
  }
  b.writeln();

  b.writeln('আরও মনোযোগ দরকার:');
  final weakSubjects = s.subjects.where((x) => x.strength <= 2).map((x) => x.name).toList();
  if (weakSubjects.isNotEmpty) {
    b.writeln('• ${weakSubjects.join(', ')} বিষয়ে একটু বেশি সময় দিতে হবে।');
  }
  if (s.weakTopics.isNotEmpty) {
    b.writeln('• ${s.weakTopics.take(4).map((t) => t.name).join(', ')} — এখানে বারবার আটকে যাচ্ছে।');
  }
  if (s.behaviour.isNotEmpty) {
    final recent = s.recentBehaviour;
    final punctual = recent.map((e) => e.punctuality).reduce((a, c) => a + c) / recent.length;
    final homework = recent.map((e) => e.homework).reduce((a, c) => a + c) / recent.length;
    if (punctual < 3.5) {
      b.writeln('• ক্লাসে সময়মতো আসার দিকে নজর দিতে হবে।');
    }
    if (homework < 3.5) {
      b.writeln('• বাড়ির কাজ নিয়মিত জমা দেওয়ার অভ্যাস গড়ে তুলতে হবে।');
    }
    final discipline = recent.map((e) => e.discipline).reduce((a, c) => a + c) / recent.length;
    if (discipline < 3.5) {
      b.writeln('• ক্লাসে মনোযোগ ধরে রাখতে একটু সাহায্য দরকার।');
    }
  }
  if (weakSubjects.isEmpty && s.weakTopics.isEmpty) {
    b.writeln('• বিশেষ কোনো দুর্বলতা এখন ধরা পড়েনি।');
  }
  b.writeln();

  if (s.behaviour.isNotEmpty) {
    final recent = s.recentBehaviour;
    double avg(int Function(BehaviourEntry) pick) =>
        recent.map(pick).reduce((a, c) => a + c) / recent.length;
    b.writeln('আচরণ (শেষ ${recent.length} ক্লাসের গড়, ৫-এ):');
    b.writeln('• সময়মতো আসা: ${avg((e) => e.punctuality).toStringAsFixed(1)}');
    b.writeln('• মন দিয়ে শোনা: ${avg((e) => e.attention).toStringAsFixed(1)}');
    b.writeln('• বাড়ির কাজ: ${avg((e) => e.homework).toStringAsFixed(1)}');
    b.writeln('• ক্লাসে শৃঙ্খলা: ${avg((e) => e.discipline).toStringAsFixed(1)}');
    b.writeln();
  }

  b.writeln('সামগ্রিক: ${s.attention >= 55
      ? 'এখন ${s.name}-এর দিকে একটু বেশি নজর দেওয়া দরকার।'
      : s.attention >= 30
          ? 'সাধারণভাবে ভালো চলছে, তবে নিয়মিত খেয়াল রাখা দরকার।'
          : 'ভালোভাবে এগোচ্ছে।'}');

  final notes = s.notesSorted;
  if (notes.isNotEmpty) {
    b.writeln();
    b.writeln('মন্তব্য: ${notes.first.text}');
  }
  b.writeln();
  b.writeln('কোনো কিছু নিয়ে কথা বলতে চাইলে নির্দ্বিধায় জানাবেন।');
  b.writeln('— মাপকাঠি');
  return b.toString();
}

class ReportScreen extends StatefulWidget {
  final String studentId;

  const ReportScreen({super.key, required this.studentId});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  late TextEditingController _controller;
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    final store = AppScope.of(context);
    final s = store.students.where((e) => e.id == widget.studentId).firstOrNull;
    _controller = TextEditingController(
      text: s == null ? '' : buildParentReport(s, store.batchName(s.batchId)),
    );
    _ready = true;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('অভিভাবকের রিপোর্ট')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text('লেখাটা ইচ্ছেমতো বদলাতে পারেন, তারপর কপি বা শেয়ার করুন।',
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
                    await Clipboard.setData(ClipboardData(text: _controller.text));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('কপি হয়েছে। WhatsApp-এ পেস্ট করুন।')),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('কপি করুন'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => Share.share(_controller.text),
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: const Text('শেয়ার'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
