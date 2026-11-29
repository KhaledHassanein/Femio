// Shown when the phone would not hand over the record's key at start (build 10, audit 4b).
//
// Why it exists: a Keystore or storage hiccup is not a damaged record. Before build 10 any
// failure set her intact file aside and offered "start over", and she could have thrown a
// good record away. Now the file is left exactly as it was and she is asked to try again.

import 'package:flutter/material.dart';

import '../../app.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/femio_theme.dart';
import '../../theme/spacing.dart';

/// "Your records are safe, try again", with one button that reads the record again.
class RecordUnavailableScreen extends StatefulWidget {
  const RecordUnavailableScreen({super.key, required this.controller});
  final FemioController controller;

  @override
  State<RecordUnavailableScreen> createState() => _RecordUnavailableScreenState();
}

class _RecordUnavailableScreenState extends State<RecordUnavailableScreen> {
  bool _trying = false;

  Future<void> _retry() async {
    setState(() => _trying = true);
    try {
      await widget.controller.load();
    } finally {
      if (mounted) setState(() => _trying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final p = context.palette;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(space6),
          children: [
            Semantics(header: true, child: Text(l.recordUnavailableTitle, style: t.headlineMedium)),
            const SizedBox(height: space3),
            Text(l.recordUnavailableBody, style: t.bodyMedium?.copyWith(color: p.textMuted)),
            const SizedBox(height: space6),
            FilledButton.icon(
              onPressed: _trying ? null : _retry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l.recordUnavailableRetry),
            ),
          ],
        ),
      ),
    );
  }
}
