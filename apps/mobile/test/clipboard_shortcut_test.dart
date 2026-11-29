// Build 10: the clipboard check that froze a Pixel 10 Pro never reaches Android, and every
// other platform message still does.

import 'dart:ui' as ui;

import 'package:femio/app_binding.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _Recorder implements BinaryMessenger {
  final sent = <String>[];

  @override
  Future<ByteData?>? send(String channel, ByteData? message) {
    sent.add(const JSONMethodCodec().decodeMethodCall(message).method);
    return Future.value(const JSONMethodCodec().encodeSuccessEnvelope(null));
  }

  @override
  void setMessageHandler(String channel, MessageHandler? handler) {}

  @override
  Future<void> handlePlatformMessage(String channel, ByteData? data, ui.PlatformMessageResponseCallback? callback) async {}
}

void main() {
  const codec = JSONMethodCodec();

  test('Clipboard.hasStrings is answered here, as "yes", without asking Android', () async {
    final android = _Recorder();
    final messenger = ClipboardCheckShortcut(android);
    final reply = await messenger.send('flutter/platform', codec.encodeMethodCall(const MethodCall('Clipboard.hasStrings', 'text/plain')));
    expect(codec.decodeEnvelope(reply!), {'value': true});
    expect(android.sent, isEmpty);
  });

  test('reading the clipboard and every other call still go to Android', () async {
    final android = _Recorder();
    final messenger = ClipboardCheckShortcut(android);
    await messenger.send('flutter/platform', codec.encodeMethodCall(const MethodCall('Clipboard.getData', 'text/plain')));
    await messenger.send('flutter/platform', codec.encodeMethodCall(const MethodCall('HapticFeedback.vibrate')));
    expect(android.sent, ['Clipboard.getData', 'HapticFeedback.vibrate']);
  });
}
