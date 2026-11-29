// Build 10: the app loads only her language's guides (no English fallback merge), which is
// safe only while every language carries every guide. This fails the day one goes missing.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Set<String> _slugs(String lang) =>
    {for (final a in jsonDecode(File('assets/content/$lang.json').readAsStringSync()) as List) (a as Map)['slug'] as String};

void main() {
  final english = _slugs('en');
  for (final lang in ['ar', 'fr', 'es']) {
    test('$lang carries every English guide', () {
      expect(english.difference(_slugs(lang)), isEmpty);
    });
  }
}
