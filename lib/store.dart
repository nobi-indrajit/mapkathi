import 'dart:convert';

import 'package:flutter/material.dart';

import 'models.dart';
import 'storage/storage.dart';

class AppStore extends ChangeNotifier {
  final List<Student> students = [];
  final List<Batch> batches = [];
  ThemeMode themeMode = ThemeMode.system;
  bool ready = false;
  bool storageAvailable = true;
  String? storageWarning;

  Future<void> init() async {
    storageAvailable = Storage.available;
    storageWarning = Storage.unavailableMessage;
    final raw = await Storage.read();
    if (raw != null && raw.trim().isNotEmpty) {
      try {
        _load(raw);
      } catch (_) {}
    }
    ready = true;
    notifyListeners();
  }

  void _load(String raw) {
    final map = jsonDecode(raw);
    if (map is! Map) return;
    final j = Map<String, dynamic>.from(map);
    students
      ..clear()
      ..addAll(((j['students'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => Student.fromJson(Map<String, dynamic>.from(e))));
    batches
      ..clear()
      ..addAll(((j['batches'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => Batch.fromJson(Map<String, dynamic>.from(e))));
    final t = asStr(j['theme'], 'system');
    themeMode = ThemeMode.values.firstWhere((m) => m.name == t,
        orElse: () => ThemeMode.system);
  }

  Map<String, dynamic> toJson() => {
        'app': 'mapkathi',
        'version': 1,
        'savedAt': DateTime.now().toIso8601String(),
        'theme': themeMode.name,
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

  String batchName(String id) {
    final b = batchById(id);
    if (b == null || b.name.trim().isEmpty) return 'ব্যাচ নেই';
    return b.name;
  }

  List<Student> studentsOfBatch(String batchId) =>
      students.where((s) => s.batchId == batchId).toList();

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

  Future<String> exportBackup() =>
      Storage.exportBackup(exportJson(), backupFileName());

  /// Returns null on cancel, an error message on failure, '' on success.
  Future<String?> importBackup() async {
    final raw = await Storage.importBackup();
    if (raw == null) return null;
    try {
      _load(raw);
    } catch (_) {
      return 'ফাইলটি পড়া গেল না। মাপকাঠির ব্যাকআপ ফাইল হলে আবার চেষ্টা করুন।';
    }
    await persist();
    return '';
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
