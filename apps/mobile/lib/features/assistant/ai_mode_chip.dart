// The AI mode chip: shows how femio uses AI right now and changes it in one tap (build 9).
//
// Why it exists: the owner could not find where to choose "no AI", "AI on this phone" or
// "Cloud boost"; the choice sat three levels deep in Settings. Google's People + AI
// Guidebook asks that such controls be easy to find, select and reverse. The chip sits at
// the top of Ask femio and in Settings; tapping it opens the same AI choices wizard, so
// consent and its receipt still happen in one place (ADR-080).

import 'package:flutter/material.dart';

import '../../app.dart';
import '../../l10n/app_localizations.dart';
import 'ai_choices_wizard.dart';

/// A chip with the current AI mode; tapping opens the AI choices at that mode.
///
/// Rebuilds when [controller] changes, so it shows the new mode as soon as she saves.
/// Renders nothing before a profile exists.
class AiModeChip extends StatelessWidget {
  const AiModeChip({super.key, required this.controller});
  final FemioController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final settings = controller.profile?.settings;
          if (settings == null) return const SizedBox.shrink();
          final l = L10n.of(context);
          final mode = currentAiMode(assistantOn: settings.assistantOn, cloud: settings.cloud);
          final (icon, label) = switch (mode) {
            AiMode.off => (Icons.do_not_disturb_on_outlined, l.aiModeChipOff),
            AiMode.phone => (Icons.phone_android_rounded, l.aiModeChipPhone),
            AiMode.cloud => (Icons.cloud_queue_rounded, l.aiModeChipCloud),
          };
          return Tooltip(
            message: l.aiModeChipTip,
            child: ActionChip(
              avatar: Icon(icon),
              label: Row(mainAxisSize: MainAxisSize.min, children: [
                Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
                const Icon(Icons.arrow_drop_down_rounded),
              ]),
              onPressed: () => openAiChoicesWizard(context, controller, start: mode),
            ),
          );
        },
      );
}
