import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';

Future<void> openStudentEditor(BuildContext context, {Student? student}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _StudentEditorSheet(student: student),
  );
}

class _StudentEditorSheet extends StatefulWidget {
  final Student? student;

  const _StudentEditorSheet({this.student});

  @override
  State<_StudentEditorSheet> createState() => _StudentEditorSheetState();
}

class _StudentEditorSheetState extends State<_StudentEditorSheet> {
  late final TextEditingController _name;
  late final TextEditingController _className;
  late final TextEditingController _guardian;
  late final TextEditingController _phone;
  String _batchId = '';

  @override
  void initState() {
    super.initState();
    final s = widget.student;
    _name = TextEditingController(text: s?.name ?? '');
    _className = TextEditingController(text: s?.className ?? '');
    _guardian = TextEditingController(text: s?.guardianName ?? '');
    _phone = TextEditingController(text: s?.guardianPhone ?? '');
    _batchId = s?.batchId ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _className.dispose();
    _guardian.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final store = AppScope.of(context);
    final name = _name.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ছাত্রের নাম লিখুন')),
      );
      return;
    }
    if (widget.student == null) {
      await store.addStudent(Student(
        name: name,
        className: _className.text.trim(),
        batchId: _batchId,
        guardianName: _guardian.text.trim(),
        guardianPhone: _phone.text.trim(),
      ));
    } else {
      final s = widget.student!;
      s.name = name;
      s.className = _className.text.trim();
      s.batchId = _batchId;
      s.guardianName = _guardian.text.trim();
      s.guardianPhone = _phone.text.trim();
      await store.updateStudent(s);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final insets = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + insets),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.student == null ? 'নতুন ছাত্র' : 'ছাত্রের তথ্য সম্পাদনা',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'নাম'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _className,
              decoration: const InputDecoration(
                  labelText: 'ক্লাস', hintText: 'যেমন: পঞ্চম শ্রেণি'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _batchId.isEmpty ? '' : _batchId,
              decoration: const InputDecoration(labelText: 'ব্যাচ'),
              items: [
                const DropdownMenuItem(value: '', child: Text('ব্যাচ নেই')),
                for (final b in store.batches)
                  DropdownMenuItem(value: b.id, child: Text(b.name)),
              ],
              onChanged: (v) => setState(() => _batchId = v ?? ''),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _guardian,
              decoration: const InputDecoration(labelText: 'অভিভাবকের নাম'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'অভিভাবকের ফোন'),
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: _save, child: const Text('সংরক্ষণ করুন')),
          ],
        ),
      ),
    );
  }
}
