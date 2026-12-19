// ignore_for_file: avoid_relative_lib_imports, avoid_print, unnecessary_brace_in_string_interps
// Run: dart run tool/phone_check.dart
import '../lib/phone.dart';

void main() {
  const cases = <String>[
    '9876543210',
    '98765 43210',
    '+91 98765 43210',
    '+919876543210',
    '098765 43210',
    '+91-98765-43210',
    '(98765) 43210',
    '',
    '+',
    '987',
    '+1 415 555 0123',
  ];
  for (final c in cases) {
    print('in="${c}" dial="${phoneDialDigits(c)}" show="${hasPhone(c)}" pretty="${prettyPhone(c)}"');
  }
}
