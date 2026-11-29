// Hands text to Android's own share sheet (R10.2, R8.27).
//
// Why it exists: the visit pack is hers to send to a clinic, a partner or her notes. The
// system sheet lets her pick the app; femio itself sends nothing and adds no sharing SDK or
// dependency. The Kotlin side is a few lines in `MainActivity.kt` (channel `femio/share`).

import 'package:flutter/services.dart';

/// The channel name; tests mock it.
const shareChannel = MethodChannel('femio/share');

/// Milliseconds since the phone started, counting deep sleep (Android's elapsedRealtime). The
/// auto-lock measures time away with it, because the wall clock can be moved by hand (audit 4c)
/// and Dart's own Stopwatch stops while the phone sleeps. Null off Android or on failure.
Future<int?> bootClockMillis() async {
  try {
    return await shareChannel.invokeMethod<int>('bootClock');
  } on MissingPluginException {
    return null;
  } on PlatformException {
    return null;
  }
}

/// Opens Google AICore's page in Google Play, where she can update it so Gemini Nano can run.
/// Returns false when nothing could open it (tests, other platforms).
Future<bool> openAicoreInPlay() async {
  try {
    return await shareChannel.invokeMethod<bool>('aicoreStore') ?? false;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}

/// Opens the system share sheet with [text]. Returns false when the sheet could not open
/// (no Android host, as in tests or on another platform), so the caller can fall back to
/// copying the text instead. [to] pre-fills the recipient where the chosen app is e-mail.
Future<bool> shareText(String text, {String? subject, String? to}) async {
  try {
    return await shareChannel.invokeMethod<bool>('text', {'text': text, 'subject': subject, 'to': to}) ?? false;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}
