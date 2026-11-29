// Reading time of a bundled guide.
//
// Why it exists: `domain/reading_time.dart` counts words in plain text; a guide stores its
// body as Lexical JSON, so this thin adapter flattens it (via `guide_text.dart`) first.

import '../domain/reading_time.dart';
import 'guide_text.dart';
import 'library.dart';

/// Whole minutes to read [article]: title, summary and every body paragraph.
int articleReadingMinutes(Article article) {
  final g = guideTextOf(article);
  return readingMinutes([g.title, g.excerpt, ...g.paragraphs].join(' '));
}
