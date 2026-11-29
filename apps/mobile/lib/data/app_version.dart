// Reads the installed app version for Settings → About (build 9).
//
// Why it exists: support and testers need to know which build she runs. Android knows the
// version; a few lines in `MainActivity.kt` hand it over on the existing `femio/share`
// channel, so no plugin or dependency is added.

import 'package:flutter/services.dart';

import 'share_channel.dart';

/// The installed version, e.g. "1.0.0 (9)": the version name, then the version code.
///
/// Returns null where Android is not there to ask (tests, other platforms) or the call
/// fails, so the caller simply shows no version line.
Future<String?> readAppVersion() async {
  try {
    return await shareChannel.invokeMethod<String>('version');
  } on MissingPluginException {
    return null;
  } on PlatformException {
    return null;
  }
}
