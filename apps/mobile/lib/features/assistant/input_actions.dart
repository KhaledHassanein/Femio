// The two buttons at the end of every assistant text box: add a report, and speak
// (owner 2026-11-28).
//
// Why it exists: she looked for a way to add a photo or PDF of a report from where she talks to
// femio and did not find it (it lived only behind the "+" tab). Every box where she writes to
// the assistant (Ask femio, Say it, After a visit) now ends with the same pair: a "+" that
// starts "Read a report" (camera, photo library or files, several at once; read, then checked
// line by line before saving) and the mic, side by side as in the chat apps she knows.

import 'package:flutter/material.dart';

import '../../app.dart';
import '../record/scan_report.dart';
import 'attach_picker.dart';
import 'mic_button.dart';

/// A "+" and a mic for a text field's `suffixIcon`. [text] is the field the mic fills;
/// [controller] and [today] (ISO day) start the report reader. [enabled] greys both out while
/// the screen is busy.
class AssistantInputActions extends StatelessWidget {
  const AssistantInputActions({
    super.key,
    required this.text,
    required this.controller,
    required this.today,
    this.enabled = true,
  });

  final TextEditingController text;
  final FemioController controller;
  final String today;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      AttachButton(onPressed: enabled ? () => startScanReport(context, controller: controller, today: today) : null),
      MicButton(controller: text, enabled: enabled),
    ]);
  }
}
