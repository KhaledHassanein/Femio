// The guide library inside the app: the reviewed articles, bundled as assets.
//
// Why it exists: the website's guides are the product's medical voice, and the app
// must carry them without a network (ADR-070). `scripts/content/build-content.mjs`
// writes `assets/content/<locale>.json` from the same source the website reads, so
// both show the same words. Loading is lazy and cached: nothing is parsed until she
// opens Learn, and nothing is parsed twice.
//
// Build 9: the files are about 3 MB each and an Arabic reader needs two (hers and the
// English fallback). Parsing them on the UI thread froze the app for seconds ("app not
// responding"), and several screens asking at once parsed them several times. Now the
// parse runs on a background isolate and every caller shares one pending load.

import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:isolate';

import 'package:flutter/services.dart' show rootBundle;

import '../domain/assistant/guide_search.dart' show GuideText;
import 'guide_text.dart';

/// One guide as the build script writes it: the rich text is the website's Lexical
/// JSON tree, rendered by `widgets/lexical_view.dart`.
class Article {
  const Article({
    required this.slug,
    required this.title,
    required this.excerpt,
    required this.body,
    required this.sources,
    required this.reviewer,
    required this.lastReviewed,
    required this.disclaimerType,
    required this.locale,
  });

  final String slug;
  final String title;
  final String excerpt;

  /// The Lexical root node (`{"root": {...}}`).
  final Map<String, Object?> body;
  final List<ArticleSource> sources;

  /// The reviewing clinician's name, or null while review is pending.
  final String? reviewer;

  /// ISO date of the review, or null.
  final String? lastReviewed;
  final String disclaimerType;

  /// The language the text is in: her locale, or `en` when it fell back.
  final String locale;

  static Article fromJson(Map<String, Object?> j, String locale) => Article(
        slug: j['slug'] as String,
        title: j['title'] as String,
        excerpt: (j['excerpt'] as String?) ?? '',
        body: Map<String, Object?>.from((j['body'] as Map?) ?? const {}),
        sources: [
          for (final s in (j['sources'] as List?) ?? const [])
            ArticleSource(title: (s as Map)['title'] as String, url: s['url'] as String?),
        ],
        reviewer: j['reviewer'] as String?,
        lastReviewed: (j['lastReviewed'] as String?)?.substring(0, 10),
        disclaimerType: (j['disclaimerType'] as String?) ?? 'general',
        locale: locale,
      );
}

/// A cited source: the guideline or page the guide rests on.
class ArticleSource {
  const ArticleSource({required this.title, this.url});
  final String title;
  final String? url;
}

/// Slugs the wedge leads with, in the order the website's `topics.ts` lists them:
/// trying to conceive, then pregnancy, then PCOS. Everything else stays reachable
/// below (rule 2); this only decides what comes first.
const wedgeSlugs = [
  'trying-to-conceive-guide',
  'fertile-window-explained',
  'irregular-cycles-and-timing',
  'when-to-take-pregnancy-test',
  'age-and-fertility',
  'preconception-appointment',
  'pcos-and-fertility',
  'when-to-seek-fertility-help',
  'pregnancy-basics',
  'early-pregnancy-changes',
  'first-pregnancy-appointment',
  'pregnancy-warning-signs',
  'pcos-signs',
  'how-pcos-is-assessed',
  'pcos-lifestyle-and-weight',
  'pcos-insulin-resistance',
  'pcos-treatment-options-to-discuss',
  'pcos-hair-skin-and-mood',
];

/// Loads and caches the guides for a language. Build 10: her language only (every language
/// carries all guides, checked by `test/content_languages_test.dart`); English only when her
/// file is missing or empty.
class Library {
  Library({Future<String> Function(String path)? load}) : _load = load ?? rootBundle.loadString;
  final Future<String> Function(String path) _load;
  final Map<String, List<Article>> _cache = {};
  final Map<String, List<GuideText>> _texts = {};

  /// Loads in progress, shared so screens asking at the same time parse the files once.
  final Map<String, Future<List<Article>>> _pending = {};

  /// Every guide for [locale], ordered wedge first, then by title; the English guides
  /// (marked by [Article.locale]) when her language has none.
  Future<List<Article>> articles(String locale) async {
    final done = _cache[locale];
    if (done != null) return done;
    // Each caller awaits in its own async call, so its future belongs to its own zone.
    final list = await (_pending[locale] ??= _build(locale));
    _pending.remove(locale);
    return _cache[locale] = list;
  }

  /// The plain text of [locale]'s guides for Ask femio's related-guides search, made in the
  /// same background pass that parses the file, so a question never waits for it.
  Future<List<GuideText>> guideTexts(String locale) async {
    await articles(locale);
    return _texts[locale] ?? const [];
  }

  Future<List<Article>> _build(String locale) async {
    var parsed = await _read(locale);
    if (parsed.articles.isEmpty && locale != 'en') parsed = await _read('en');
    final order = {for (final (i, a) in parsed.articles.indexed) a.slug: i};
    final list = parsed.articles.toList()
      ..sort((a, b) {
        final ia = wedgeSlugs.indexOf(a.slug);
        final ib = wedgeSlugs.indexOf(b.slug);
        if (ia != ib) return (ia == -1 ? wedgeSlugs.length : ia).compareTo(ib == -1 ? wedgeSlugs.length : ib);
        return a.title.compareTo(b.title);
      });
    _texts[locale] = [for (final a in list) parsed.texts[order[a.slug]!]];
    return list;
  }

  Future<ParsedGuides> _read(String locale) async {
    try {
      final text = await _load('assets/content/$locale.json');
      return _offMain ? await Isolate.run(() => parseGuides(text, locale)) : parseGuides(text, locale);
    } catch (_) {
      // A missing or empty file is "no translations", never a crash.
      return (articles: const <Article>[], texts: const <GuideText>[]);
    }
  }
}

/// Widget tests drive fake time, which a background isolate would escape; the app parses
/// off the UI thread.
final bool _offMain = !Platform.environment.containsKey('FLUTTER_TEST');

/// One content file parsed: the guides, and their plain text in the same order.
typedef ParsedGuides = ({List<Article> articles, List<GuideText> texts});

/// [parseArticles] plus each guide's plain text, in one pass. Top-level for a background isolate.
ParsedGuides parseGuides(String text, String locale) {
  final articles = parseArticles(text, locale);
  return (articles: articles, texts: [for (final a in articles) guideTextOf(a)]);
}

/// Parses one content file ([text], the JSON list the build script writes) into guides
/// tagged with [locale]. Top-level so a background isolate can run it; throws on bad JSON.
List<Article> parseArticles(String text, String locale) {
  final raw = jsonDecode(text) as List;
  return [for (final j in raw) Article.fromJson(Map<String, Object?>.from(j as Map), locale)];
}
