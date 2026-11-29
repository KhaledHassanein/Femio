// How long a guide takes to read, as whole minutes.
//
// Why it exists: the Learn list shows "4 min read" on each card so she can choose a guide
// that fits the time she has. The estimate is a pure function of the text so it can be
// unit-tested and the same on every screen.

/// Words a reader covers in a minute (a common average for adult silent reading).
const int readingWordsPerMinute = 200;

/// Whole minutes needed to read [text]: its words (runs of non-space characters) divided
/// by [readingWordsPerMinute], rounded up, never below 1. Empty text is 1 minute.
int readingMinutes(String text) {
  final words = text.trim().isEmpty ? 0 : text.trim().split(RegExp(r'\s+')).length;
  final minutes = (words / readingWordsPerMinute).ceil();
  return minutes < 1 ? 1 : minutes;
}
