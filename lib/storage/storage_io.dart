import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Android/desktop storage: one JSON document in the app's documents folder.
class Storage {
  static const String fileName = 'mapkathi_data.json';

  static bool get available => true;

  static String? get unavailableMessage => null;

  static Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$fileName');
  }

  static Future<String?> read() async {
    try {
      final f = await _file();
      if (await f.exists()) return await f.readAsString();
    } catch (_) {}
    return null;
  }

  static Future<void> write(String data) async {
    final f = await _file();
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(data, flush: true);
    await tmp.rename(f.path);
  }

  static Future<String> exportBackup(String data, String filename) async {
    final dir = await getTemporaryDirectory();
    final f = File('${dir.path}/$filename');
    await f.writeAsString(data, flush: true);
    await Share.shareXFiles([XFile(f.path, mimeType: 'application/json')],
        subject: 'মাপকাঠি ব্যাকআপ');
    return 'ব্যাকআপ ফাইল তৈরি হয়েছে। শেয়ার মেনু থেকে সংরক্ষণ করুন।';
  }

  static Future<String?> importBackup() async {
    final res = await FilePicker.platform.pickFiles(withData: true);
    if (res == null || res.files.isEmpty) return null;
    final file = res.files.first;
    if (file.bytes != null) return utf8.decode(file.bytes!);
    if (file.path != null) return File(file.path!).readAsString();
    return null;
  }
}
