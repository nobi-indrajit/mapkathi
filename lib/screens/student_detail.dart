import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'report.dart';
import 'student_editor.dart';

Future<void> openStudent(BuildContext context, String id) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => StudentDetailScreen(studentId: id)),
  );
}

class StudentDetailScreen extends StatelessWidget {
  final String studentId;

  const StudentDetailScreen({super.key, required this.studentId});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final student = store.students.where((s) => s.id == studentId).firstOrNull;
    if (student == null) {
      return const Scaffold(body: Center(child: Text('ছাত্র পাওয়া যায়নি')));
    }
    final scheme = Theme.of(context).colorScheme;
    final behaviour = student.behaviourSorted;

    return Scaffold(
      appBar: AppBar(
        title: Text(student.name),
        actions: [
          IconButton(
            tooltip: 'সম্পাদনা',
            onPressed: () => openStudentEditor(context, student: student),
            icon: const Icon(Icons.edit_outlined),
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'delete') {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('ছাত্র মুছে ফেলবেন?'),
                    content: Text('${student.name}-এর সব তথ্য, নোট আর রেকর্ড মুছে যাবে।'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('না')),
                      FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('মুছুন')),
                    ],
                  ),
                );
                if (ok == true) {
                  await store.deleteStudent(student.id);
                  if (context.mounted) Navigator.of(context).pop();
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'delete', child: Text('ছাত্র মুছে ফেলুন')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 32),
        children: [
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ScoreRing(student.attention, size: 62, caption: 'নজর'),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(student.name,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Text(
                            [
                              if (student.className.isNotEmpty) student.className,
                              store.batchName(student.batchId),
                              if (student.guardianName.isNotEmpty)
                                'অভিভাবক: ${student.guardianName}',
                            ].join(' • '),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                          const SizedBox(height: 8),
                          Pill(attentionLabel(student.attention),
                              color: attentionColor(student.attention)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _kv(context, 'বিষয়ের গড়', student.subjects.isEmpty
                    ? 'এখনও নেই'
                    : '${student.subjectAvg.toStringAsFixed(1)}/৫'),
                _kv(context, 'আচরণের গড় (শেষ ৫)', student.behaviour.isEmpty
                    ? 'এখনও নেই'
                    : '${student.behaviourAvg.toStringAsFixed(1)}/৫'),
                _kv(context, 'দুর্বল টপিক', '${student.weakTopics.length} টি'),
                _kv(context, 'শক্ত টপিক', '${student.strongTopics.length} টি'),
                if (behaviour.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text('আচরণের ধারা',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant)),
                  const SizedBox(height: 6),
                  Sparkline(behaviour.reversed.map((b) => b.mean).toList()),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => ReportScreen(studentId: student.id))),
                    icon: const Icon(Icons.description_outlined),
                    label: const Text('অভিভাবকের রিপোর্ট তৈরি করুন'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          SectionTitle('বিষয় ও টপিক',
              subtitle: 'কোন বিষয়ে কতটা শক্ত, কোন টপিকে আটকে আছে',
              trailing: TextButton.icon(
                onPressed: () => _editSubject(context, student, null),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('বিষয়'),
              )),
          if (student.subjects.isEmpty)
            SoftCard(
              child: Text('বিষয় যোগ করুন, তারপর ভেতরে টপিক যোগ করে শক্তি ঠিক করুন।',
                  style: TextStyle(color: scheme.onSurfaceVariant)),
            )
          else
            ...student.subjects.map((sub) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SoftCard(
                    padding: const EdgeInsets.all(14),
                    onTap: () => _editSubject(context, student, sub),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(sub.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700)),
                            ),
                            Pill(ratingWord(sub.strength),
                                color: ratingColor(sub.strength)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        MeterBar(sub.strength / 5, color: ratingColor(sub.strength)),
                        if (sub.topics.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: sub.topics
                                .map((t) => Pill(
                                      t.name,
                                      color: t.isWeak
                                          ? const Color(0xFFD04B4B)
                                          : t.isStrong
                                              ? const Color(0xFF2E9168)
                                              : scheme.onSurfaceVariant,
                                      icon: t.isWeak
                                          ? Icons.trending_down_rounded
                                          : t.isStrong
                                              ? Icons.trending_up_rounded
                                              : null,
                                    ))
                                .toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                )),
          const SizedBox(height: 22),
          SectionTitle('আচরণ (তারিখ ধরে)',
              subtitle: 'সময়মতো আসা, মন দিয়ে শোনা, বাড়ির কাজ, ক্লাসে শৃঙ্খলা',
              trailing: TextButton.icon(
                onPressed: () => _addBehaviour(context, student),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('এন্ট্রি'),
              )),
          if (behaviour.isEmpty)
            SoftCard(
              child: Text('প্রতিটি ক্লাসের পর এক মিনিটে এন্ট্রি দিন। তাহলে ধারা আর নজরের হিসাব তৈরি হবে।',
                  style: TextStyle(color: scheme.onSurfaceVariant)),
            )
          else
            ...behaviour.take(12).map((b) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SoftCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(shortDate(b.date),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700)),
                            const Spacer(),
                            Pill('গড় ${b.mean.toStringAsFixed(1)}/৫',
                                color: ratingColor(b.mean.round())),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _scoreRow(context, 'সময়মতো', b.punctuality),
                        _scoreRow(context, 'মনোযোগ', b.attention),
                        _scoreRow(context, 'বাড়ির কাজ', b.homework),
                        _scoreRow(context, 'শৃঙ্খলা', b.discipline),
                        if (b.note.trim().isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(b.note, style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ],
                    ),
                  ),
                )),
          const SizedBox(height: 22),
          SectionTitle('নোট',
              subtitle: 'যা কোনো ছকে বাঁধা যায় না',
              trailing: TextButton.icon(
                onPressed: () => _addNote(context, student),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('নোট'),
              )),
          if (student.notes.isEmpty)
            SoftCard(
              child: Text('ছোট ছোট কথা লিখে রাখুন, পরে কাজে লাগবে।',
                  style: TextStyle(color: scheme.onSurfaceVariant)),
            )
          else
            ...student.notesSorted.map((n) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SoftCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(shortDate(n.date),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant)),
                        const SizedBox(height: 6),
                        Text(n.text),
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }

  Widget _kv(BuildContext context, String k, String v) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
              child: Text(k,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant))),
          Text(v,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _scoreRow(BuildContext context, String label, int v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
              width: 78,
              child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Expanded(child: MeterBar(v / 5, color: ratingColor(v), height: 6)),
          const SizedBox(width: 8),
          Text('$v', style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  Future<void> _editSubject(BuildContext context, Student student, SubjectRecord? subject) async {
    final store = AppScope.of(context);
    final result = await showDialog<SubjectRecord>(
      context: context,
      builder: (_) => _SubjectDialog(subject: subject),
    );
    if (result == null) return;
    final i = student.subjects.indexWhere((s) => s.id == result.id);
    if (i >= 0) {
      student.subjects[i] = result;
    } else {
      student.subjects.add(result);
    }
    await store.updateStudent(student);
  }

  Future<void> _addBehaviour(BuildContext context, Student student) async {
    final store = AppScope.of(context);
    final entry = await showModalBottomSheet<BehaviourEntry>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _BehaviourSheet(),
    );
    if (entry == null) return;
    student.behaviour.add(entry);
    await store.updateStudent(student);
  }

  Future<void> _addNote(BuildContext context, Student student) async {
    final store = AppScope.of(context);
    final text = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _NoteSheet(),
    );
    if (text == null || text.trim().isEmpty) return;
    student.notes.add(NoteEntry(date: DateTime.now(), text: text.trim()));
    await store.updateStudent(student);
  }
}

class _SubjectDialog extends StatefulWidget {
  final SubjectRecord? subject;

  const _SubjectDialog({this.subject});

  @override
  State<_SubjectDialog> createState() => _SubjectDialogState();
}

class _SubjectDialogState extends State<_SubjectDialog> {
  late final TextEditingController _name;
  late int _strength;
  late List<Topic> _topics;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.subject?.name ?? '');
    _strength = widget.subject?.strength ?? 3;
    _topics = [...(widget.subject?.topics ?? <Topic>[])];
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _addTopic() async {
    final topic = await showDialog<Topic>(
      context: context,
      builder: (_) => const _TopicDialog(),
    );
    if (topic != null) setState(() => _topics.add(topic));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.subject == null ? 'বিষয় যোগ করুন' : 'বিষয় সম্পাদনা'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'বিষয়ের নাম'),
            ),
            const SizedBox(height: 14),
            Text('শক্তি: ${ratingWord(_strength)}'),
            Slider(
              value: _strength.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              label: '$_strength',
              onChanged: (v) => setState(() => _strength = v.round()),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Expanded(child: Text('টপিক')),
                TextButton.icon(
                  onPressed: _addTopic,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('যোগ'),
                ),
              ],
            ),
            if (_topics.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 6),
                child: Text('ভেতরের টপিক আলাদা করে যোগ করা যায়।'),
              ),
            for (var i = 0; i < _topics.length; i++)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(_topics[i].name),
                subtitle: Text(
                    '${ratingWord(_topics[i].strength)}${_topics[i].struggling ? ' • আটকে আছে' : ''}'),
                trailing: IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () => setState(() => _topics.removeAt(i)),
                ),
                onTap: () async {
                  final t = await showDialog<Topic>(
                    context: context,
                    builder: (_) => _TopicDialog(topic: _topics[i]),
                  );
                  if (t != null) setState(() => _topics[i] = t);
                },
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('বাতিল')),
        FilledButton(
          onPressed: () {
            final name = _name.text.trim();
            if (name.isEmpty) return;
            Navigator.pop(
              context,
              SubjectRecord(
                id: widget.subject?.id,
                name: name,
                strength: _strength,
                topics: _topics,
              ),
            );
          },
          child: const Text('সংরক্ষণ'),
        ),
      ],
    );
  }
}

class _TopicDialog extends StatefulWidget {
  final Topic? topic;

  const _TopicDialog({this.topic});

  @override
  State<_TopicDialog> createState() => _TopicDialogState();
}

class _TopicDialogState extends State<_TopicDialog> {
  late final TextEditingController _name;
  late int _strength;
  late bool _struggling;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.topic?.name ?? '');
    _strength = widget.topic?.strength ?? 3;
    _struggling = widget.topic?.struggling ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.topic == null ? 'টপিক যোগ করুন' : 'টপিক সম্পাদনা'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _name,
            decoration: const InputDecoration(
                labelText: 'টপিক', hintText: 'যেমন: ভগ্নাংশের যোগ'),
          ),
          const SizedBox(height: 12),
          Text('শক্তি: ${ratingWord(_strength)}'),
          Slider(
            value: _strength.toDouble(),
            min: 1,
            max: 5,
            divisions: 4,
            label: '$_strength',
            onChanged: (v) => setState(() => _strength = v.round()),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _struggling,
            onChanged: (v) => setState(() => _struggling = v),
            title: const Text('এখানে বারবার ভুল করছে'),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('বাতিল')),
        FilledButton(
          onPressed: () {
            final name = _name.text.trim();
            if (name.isEmpty) return;
            Navigator.pop(
              context,
              Topic(
                id: widget.topic?.id,
                name: name,
                strength: _strength,
                struggling: _struggling,
              ),
            );
          },
          child: const Text('ঠিক আছে'),
        ),
      ],
    );
  }
}

class _BehaviourSheet extends StatefulWidget {
  const _BehaviourSheet();

  @override
  State<_BehaviourSheet> createState() => _BehaviourSheetState();
}

class _BehaviourSheetState extends State<_BehaviourSheet> {
  DateTime _date = DateTime.now();
  int _punctuality = 4;
  int _attention = 4;
  int _homework = 4;
  int _discipline = 4;
  final TextEditingController _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + insets),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('আচরণের এন্ট্রি',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (picked != null) setState(() => _date = picked);
              },
              icon: const Icon(Icons.calendar_today_rounded, size: 18),
              label: Text(shortDate(_date)),
            ),
            const SizedBox(height: 8),
            _slider('সময়মতো আসা', _punctuality, (v) => setState(() => _punctuality = v)),
            _slider('মন দিয়ে শোনা', _attention, (v) => setState(() => _attention = v)),
            _slider('বাড়ির কাজ', _homework, (v) => setState(() => _homework = v)),
            _slider('ক্লাসে শৃঙ্খলা', _discipline, (v) => setState(() => _discipline = v)),
            const SizedBox(height: 8),
            TextField(
              controller: _note,
              maxLines: 2,
              decoration: const InputDecoration(
                  labelText: 'কিছু বলার থাকলে (ঐচ্ছিক)'),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  BehaviourEntry(
                    date: _date,
                    punctuality: _punctuality,
                    attention: _attention,
                    homework: _homework,
                    discipline: _discipline,
                    note: _note.text.trim(),
                  ),
                );
              },
              child: const Text('সংরক্ষণ করুন'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _slider(String label, int value, ValueChanged<int> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ${ratingWord(value)}'),
        Slider(
          value: value.toDouble(),
          min: 1,
          max: 5,
          divisions: 4,
          label: '$value',
          onChanged: (v) => onChanged(v.round()),
        ),
      ],
    );
  }
}

class _NoteSheet extends StatefulWidget {
  const _NoteSheet();

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + insets),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('নতুন নোট',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          TextField(
            controller: _text,
            autofocus: true,
            maxLines: 4,
            decoration: const InputDecoration(hintText: 'যা মনে রাখতে চান...'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.pop(context, _text.text),
            child: const Text('সংরক্ষণ করুন'),
          ),
        ],
      ),
    );
  }
}
