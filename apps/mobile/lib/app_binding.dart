// The app's Flutter binding, with one change: the "is there text to paste?" check never
// reaches Android (build 10).
//
// Why it exists: every text box asks Android's clipboard service whether it holds text,
// when the box appears, when the app resumes and when the selection changes. Android
// answers on its main thread with a blocking call; on a Pixel 10 Pro (Android 16) that
// call waited over 5 seconds and Android showed "femio isn't responding" (ANR trace,
// 2026-11-29: ClipboardManager.hasPrimaryClip under PlatformPlugin.clipboardHasStrings).
// Answering "yes" here keeps Paste in the text menu; pasting itself still reads the
// clipboard, only when she taps Paste.

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// femio's binding: [WidgetsFlutterBinding] with [ClipboardCheckShortcut] in front of the
/// platform messenger. Create it once, before `runApp`.
class FemioBinding extends WidgetsFlutterBinding {
  @override
  BinaryMessenger createBinaryMessenger() => ClipboardCheckShortcut(super.createBinaryMessenger());
}

/// Passes every platform message through to [inner], except `Clipboard.hasStrings` on the
/// `flutter/platform` channel, which it answers itself with `{"value": true}`.
class ClipboardCheckShortcut implements BinaryMessenger {
  ClipboardCheckShortcut(this.inner);

  /// The messenger that really talks to Android.
  final BinaryMessenger inner;

  static const _codec = JSONMethodCodec();

  /// The method Flutter's text boxes call to decide whether to offer Paste.
  static const hasStringsMethod = 'Clipboard.hasStrings';

  @override
  Future<ByteData?>? send(String channel, ByteData? message) {
    if (channel == SystemChannels.platform.name && message != null && _isHasStrings(message)) {
      return SynchronousFuture(_codec.encodeSuccessEnvelope(const <String, Object?>{'value': true}));
    }
    return inner.send(channel, message);
  }

  bool _isHasStrings(ByteData message) {
    try {
      return _codec.decodeMethodCall(message).method == hasStringsMethod;
    } on Object {
      return false; // not a method call this codec reads: let it through untouched
    }
  }

  @override
  void setMessageHandler(String channel, MessageHandler? handler) => inner.setMessageHandler(channel, handler);

  @override
  // ignore: deprecated_member_use
  Future<void> handlePlatformMessage(String channel, ByteData? data, ui.PlatformMessageResponseCallback? callback) =>
      // ignore: deprecated_member_use
      inner.handlePlatformMessage(channel, data, callback);
}
