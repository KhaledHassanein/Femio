// Build 9 (owner report 2026-11-29): the theme choice is kept with her settings, and the
// guide library parses each language once even when several screens ask at the same time.

import 'package:femio/data/library.dart';
import 'package:femio/data/profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('theme choice', () {
    test('defaults to the phone setting and survives a backup', () {
      expect(const AppSettings().theme, themeSystem);
      final dark = const AppSettings().copyWith(theme: themeDark);
      expect(AppSettings.fromJson(dark.toJson()).theme, themeDark);
    });

    test('an older record or an unknown value reads as the phone setting', () {
      expect(AppSettings.fromJson(const {}).theme, themeSystem);
      expect(AppSettings.fromJson(const {'theme': 'purple'}).theme, themeSystem);
    });
  });

  group('library', () {
    const one = '[{"slug":"a","title":"A","excerpt":"x","body":{},"sources":[],'
        '"reviewer":"r","lastReviewed":"2026-01-01","disclaimerType":"general"}]';

    test('screens asking at the same time share one read per file', () async {
      final reads = <String>[];
      final library = Library(load: (path) async {
        reads.add(path);
        return one;
      });
      final both = await Future.wait([library.articles('ar'), library.articles('ar'), library.articles('ar')]);
      expect(both.every((l) => l.length == 1), isTrue);
      expect(reads, ['assets/content/ar.json', 'assets/content/en.json'], reason: 'hers and the English fallback, once each');
      await library.articles('ar');
      expect(reads.length, 2, reason: 'a later call is served from the cache');
    });

    test('parseArticles reads the build script\'s list', () {
      final list = parseArticles(one, 'en');
      expect(list.single.slug, 'a');
      expect(list.single.locale, 'en');
    });
  });
}
