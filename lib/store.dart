import 'dart:convert';

import 'package:flutter/material.dart';

import 'l10n.dart';
import 'models.dart';
import 'storage/storage.dart';

class AppStore extends ChangeNotifier {
  final List<Student> students = [];
  final List<Batch> batches = [];
  ThemeMode themeMode = ThemeMode.system;
  AppLang lang = AppLang.bn;
  /// When a backup file was last created on this device. Null means never,
  /// which is what the reminder on the dashboard keys off.
  DateTime? lastBackupAt;

  /// Reports he actually handed to a guardian, newest first. Additive: a file
  /// or backup from before this existed loads with an empty log.
  final List<ReportSend> reportLog = [];

  L get l => L(lang);
  bool ready = false;
  bool storageAvailable = true;

  Future<void> init() async {
    storageAvailable = Storage.available;
    final raw = await Storage.read();
    if (raw != null && raw.trim().isNotEmpty) {
      try {
        _load(raw);
      } catch (_) {}
    }
    ready = true;
    notifyListeners();
  }

  /// Reads a saved document into the live store.
  ///
  /// Everything is parsed into locals before a single list is touched, so a
  /// half-readable file can never leave him with an empty app. Throws
  /// [FormatException] when the text is not a মাপকাঠি document at all.
  void _load(String raw) {
    final map = jsonDecode(raw);
    if (map is! Map) {
      throw const FormatException('not a mapkathi document');
    }
    final j = Map<String, dynamic>.from(map);
    // The marker is what tells his backup apart from any other JSON file he
    // might pick - including a backup of the other app.
    if (asStr(j['app']) != 'mapkathi') {
      throw const FormatException('not a mapkathi document');
    }
    final nextStudents = ((j['students'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => Student.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    final nextBatches = ((j['batches'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => Batch.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    final nextLog = ((j['reportLog'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => ReportSend.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    final t = asStr(j['theme'], 'system');
    final nextTheme = ThemeMode.values.firstWhere((m) => m.name == t,
        orElse: () => ThemeMode.system);
    final lg = asStr(j['lang'], 'bn');
    final nextLang = lg == 'en' ? AppLang.en : AppLang.bn;
    // Additive: files written before this field existed simply have none.
    final lb = j['lastBackupAt'];
    final nextLastBackup = lb is String ? DateTime.tryParse(lb) : null;

    // Nothing can throw from here on, so the swap is all-or-nothing.
    students
      ..clear()
      ..addAll(nextStudents);
    batches
      ..clear()
      ..addAll(nextBatches);
    reportLog
      ..clear()
      ..addAll(nextLog);
    themeMode = nextTheme;
    lang = nextLang;
    lastBackupAt = nextLastBackup;
  }

  Map<String, dynamic> toJson() => {
        'app': 'mapkathi',
        'version': 1,
        'savedAt': DateTime.now().toIso8601String(),
        'theme': themeMode.name,
        'lang': lang.name,
        'lastBackupAt': lastBackupAt?.toIso8601String(),
        'reportLog': reportLog.map((e) => e.toJson()).toList(),
        'batches': batches.map((b) => b.toJson()).toList(),
        'students': students.map((s) => s.toJson()).toList(),
      };

  String exportJson() => const JsonEncoder.withIndent('  ').convert(toJson());

  String backupFileName() {
    final d = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return 'mapkathi-backup-${d.year}${two(d.month)}${two(d.day)}-${two(d.hour)}${two(d.minute)}.json';
  }

  Future<void> persist() async {
    await Storage.write(exportJson());
    notifyListeners();
  }

  Batch? batchById(String id) {
    for (final b in batches) {
      if (b.id == id) return b;
    }
    return null;
  }

  String batchName(String id, [L? language]) {
    final b = batchById(id);
    if (b == null || b.name.trim().isEmpty) {
      return (language ?? l).noBatch;
    }
    return b.name;
  }

  List<Student> studentsOfBatch(String batchId) =>
      students.where((s) => s.batchId == batchId).toList();

  Future<void> setLang(AppLang value) async {
    lang = value;
    notifyListeners();
    await persist();
  }

  Future<void> setTheme(ThemeMode mode) async {
    themeMode = mode;
    notifyListeners();
    await persist();
  }

  Future<void> addStudent(Student s) async {
    students.add(s);
    await persist();
  }

  Future<void> updateStudent(Student s) async {
    final i = students.indexWhere((e) => e.id == s.id);
    if (i >= 0) students[i] = s;
    await persist();
  }

  /// Saves a batch of behaviour entries in one write, for daily marking.
  Future<List<String>> saveEntries(Map<String, BehaviourEntry> byStudentId) async {
    final ids = <String>[];
    byStudentId.forEach((studentId, entry) {
      final i = students.indexWhere((s) => s.id == studentId);
      if (i >= 0) {
        students[i].behaviour.add(entry);
        ids.add(entry.id);
      }
    });
    await persist();
    return ids;
  }

  /// Records that a report reached a guardian. Written when he copies or opens
  /// WhatsApp, not when the report is generated: a report he never sent is not
  /// a send. The number is whatever he was addressing at that moment.
  Future<void> logReportSend({
    required String studentId,
    required DateTime forDate,
    String phone = '',
  }) async {
    reportLog.insert(
        0,
        ReportSend(
            studentId: studentId,
            forDate: forDate,
            sentAt: DateTime.now(),
            phone: phone));
    await persist();
  }

  /// Removes entries by id, for undoing a daily save.
  Future<void> removeEntries(List<String> entryIds) async {
    final set = entryIds.toSet();
    for (final s in students) {
      s.behaviour.removeWhere((e) => set.contains(e.id));
    }
    await persist();
  }

  Future<void> deleteStudent(String id) async {
    students.removeWhere((s) => s.id == id);
    await persist();
  }

  Future<void> addBatch(Batch b) async {
    batches.add(b);
    await persist();
  }

  Future<void> updateBatch(Batch b) async {
    final i = batches.indexWhere((e) => e.id == b.id);
    if (i >= 0) batches[i] = b;
    await persist();
  }

  Future<void> deleteBatch(String id) async {
    batches.removeWhere((b) => b.id == id);
    for (final s in students) {
      if (s.batchId == id) s.batchId = '';
    }
    await persist();
  }

  /// Returns 'ok' when the file was produced, 'blocked' when the browser
  /// refused it.
  Future<String> exportBackup() async {
    final result = await Storage.exportBackup(exportJson(), backupFileName());
    if (result != 'ok') return 'blocked';
    lastBackupAt = DateTime.now();
    await persist();
    return 'ok';
  }

  /// True when a backup is due: nothing saved yet, or the last one is old.
  bool get backupOverdue {
    if (students.isEmpty) return false;
    final last = lastBackupAt;
    if (last == null) return true;
    return DateTime.now().difference(last).inDays >= 14;
  }

  /// Returns null on cancel, 'ok' on success, 'notmapkathi' when the file is
  /// not one of ours, 'failed' when it cannot be read at all.
  Future<String?> importBackup() async {
    final raw = await Storage.importBackup();
    if (raw == null) return null;
    if (raw.trim().isEmpty) return 'failed';
    // A damaged file of his own deserves "could not be read", not "not ours".
    try {
      jsonDecode(raw);
    } catch (_) {
      return 'failed';
    }
    try {
      _load(raw);
    } on FormatException {
      return 'notmapkathi';
    } catch (_) {
      return 'failed';
    }
    await persist();
    return 'ok';
  }

  Future<void> clearAll() async {
    students.clear();
    batches.clear();
    await persist();
  }
}

class AppScope extends InheritedNotifier<AppStore> {
  const AppScope({super.key, required AppStore store, required super.child})
      : super(notifier: store);

  static AppStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
