// Guards the start-up freeze fixed in build 10 (ANR on a Galaxy A16, 2026-11-29): parsing the
// trusted-source registry tagged every entry with topics on Android's main thread and took
// about 12 s. Parsing now runs on a background isolate; this test keeps the parse itself cheap
// and checks the faster word matcher still finds the same topics.

import 'dart:io';

import 'package:femio/data/trusted_registry.dart';
import 'package:femio/domain/assistant/text_normal.dart';
import 'package:femio/domain/assistant/topic_lexicon.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final raw = File(registryAsset).readAsStringSync();

  test('the bundled registry parses in under 1.5 s on a desktop', () {
    parseRegistry(raw); // warm up the JIT
    final watch = Stopwatch()..start();
    final registry = parseRegistry(raw);
    watch.stop();
    // ignore: avoid_print
    print('femio-perf registry parse ${watch.elapsedMilliseconds} ms, ${registry.entries.length} entries');
    expect(registry.entries, isNotEmpty);
    expect(watch.elapsedMilliseconds, lessThan(1500));
  });

  test('the faster matcher finds exactly what the old one found, for every entry and phrase', () {
    final registry = parseRegistry(raw);
    final phrases = [for (final t in topics) for (final p in t.phrases) words(p)];
    var checked = 0;
    for (final e in registry.entries) {
      final w = words('${e.title} ${e.text}');
      for (final p in phrases) {
        expect(findPhrase(w, p) >= 0, _oldFind(w, p) >= 0, reason: '${e.id}: ${p.join(' ')}');
        checked++;
      }
    }
    expect(checked, greaterThan(1000));
    expect(findPhrase(words('بالصداع'), words('صداع')), 0);
    expect(findPhrase(words('headaches'), words('headache')), 0);
    expect(findPhrase(words('cramp'), words('cramps')), -1);
  });
}

/// The matcher as it was before the fix (allocating), kept here as the reference.
int _oldFind(List<String> haystack, List<String> phrase) {
  if (phrase.isEmpty || phrase.length > haystack.length) return -1;
  outer:
  for (var i = 0; i <= haystack.length - phrase.length; i++) {
    for (var j = 0; j < phrase.length; j++) {
      if (!_oldMatches(haystack[i + j], phrase[j])) continue outer;
    }
    return i;
  }
  return -1;
}

bool _oldMatches(String word, String phraseWord) {
  if (word == phraseWord) return true;
  const arabicPrefixes = ['ال', 'وال', 'بال', 'لل', 'فال', 'و', 'ب', 'ف', 'ل'];
  for (final p in arabicPrefixes) {
    if (word.startsWith(p) && word.substring(p.length) == phraseWord) return true;
  }
  return word == '${phraseWord}s' || word == '${phraseWord}es';
}
