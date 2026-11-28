// The title row of a tab, with the Help now and Settings buttons at its end.
//
// Why it exists: Help now must be one tap away from every tab, never only from
// Today (docs/compliance/CRISIS_RESOURCES.md; R4.8). Calendar, Log and Learn share
// this row so the button sits in the same place with the same tooltip on each. Settings
// sits beside it on every tab, as on Today (owner 2026-11-28).

import 'package:flutter/material.dart';

import '../app.dart';
import '../features/help/help_now_screen.dart';
import '../features/settings/settings_screen.dart';
import '../l10n/app_localizations.dart';
import '../theme/femio_theme.dart';

/// A tab's heading plus the Help now launcher and, when [controller] is given, Settings.
/// [trailing] goes before them.
class TabHeader extends StatelessWidget {
  const TabHeader({super.key, required this.title, this.trailing = const [], this.controller});
  final String title;
  final List<Widget> trailing;
  final FemioController? controller;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Semantics(header: true, child: Text(title, style: t.headlineMedium)),
        ),
        ...trailing,
        HelpNowButton(color: p.dangerText),
        if (controller != null) SettingsButton(controller: controller!, color: p.textMuted),
      ],
    );
  }
}

/// The red support icon that opens Help now. Today's brand row uses it too.
class HelpNowButton extends StatelessWidget {
  const HelpNowButton({super.key, required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: L10n.of(context).helpNowLauncher,
    icon: Icon(Icons.support_outlined, color: color),
    onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const HelpNowScreen())),
  );
}

/// The gear that opens Settings; Today's brand row and every tab header use it.
class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key, required this.controller, required this.color});
  final FemioController controller;
  final Color color;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: L10n.of(context).settingsTitle,
    icon: Icon(Icons.settings_outlined, color: color),
    onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => SettingsScreen(controller: controller))),
  );
}
