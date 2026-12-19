// ignore_for_file: avoid_web_libraries_in_flutter
import 'dart:convert';
import 'dart:html' as html;

import 'package:file_picker/file_picker.dart';

/// Web storage: the browser's localStorage, with an honest report when the
/// hosting frame blocks it (some embedded frames do).
class Storage {
  static const String _key = 'mapkathi_data_v1';
  static bool _probed = false;
  static bool _ok = true;

  static bool get available {
    _probe();
    return _ok;
  }

  static String? get unavailableMessage {
    _probe();
    if (_ok) return null;
    return 'এই পেজের ভেতরে ব্রাউজার স্টোরেজ বন্ধ আছে, তাই লেখা নিজে থেকে সেভ হবে না। '
        'কাজ চালিয়ে যেতে পারবেন, কিন্তু শেষে অবশ্যই ব্যাকআপ ফাইল নামিয়ে রাখুন। '
        'পেজটি নতুন ট্যাবে খুললে সাধারণত সেভ কাজ করে।';
  }

  static void _probe() {
    if (_probed) return;
    _probed = true;
    try {
      html.window.localStorage['__mapkathi_probe'] = '1';
      final v = html.window.localStorage['__mapkathi_probe'];
      html.window.localStorage.remove('__mapkathi_probe');
      _ok = v == '1';
    } catch (_) {
      _ok = false;
    }
  }

  static Future<String?> read() async {
    if (!available) return null;
    try {
      return html.window.localStorage[_key];
    } catch (_) {
      return null;
    }
  }

  static Future<void> write(String data) async {
    if (!available) return;
    try {
      html.window.localStorage[_key] = data;
    } catch (_) {}
  }

  static Future<String> exportBackup(String data, String filename) async {
    try {
      final blob = html.Blob([utf8.encode(data)], 'application/json');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final a = html.AnchorElement(href: url)
        ..download = filename
        ..style.display = 'none';
      html.document.body?.children.add(a);
      a.click();
      a.remove();
      html.Url.revokeObjectUrl(url);
      return 'ব্যাকআপ ফাইল ডাউনলোড হয়েছে।';
    } catch (_) {
      return 'এই পেজ থেকে ফাইল নামানো যাচ্ছে না। পেজটি নতুন ট্যাবে খুলে আবার চেষ্টা করুন।';
    }
  }

  static Future<String?> importBackup() async {
    final res = await FilePicker.platform.pickFiles(withData: true);
    if (res == null || res.files.isEmpty) return null;
    final file = res.files.first;
    if (file.bytes != null) return utf8.decode(file.bytes!);
    return null;
  }
}
