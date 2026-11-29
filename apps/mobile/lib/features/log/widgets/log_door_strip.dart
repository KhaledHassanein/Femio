// The two shortcuts above the Log sections: "Say it" and "Add a report".
//
// Why it exists: as two full-width buttons they pushed the Period section below the fold.
// Side by side in one compact strip they cost one row. Large text (a 1.6x setting) would
// squeeze two columns, so the strip stacks them instead of clipping the words.

import 'package:flutter/material.dart';

import '../../../theme/spacing.dart';

/// Text scale from which the two buttons stack instead of sitting side by side.
const double logDoorStackScale = 1.3;

/// Two equal buttons in a row; stacked when text is large. Each is a label plus an icon;
/// the labels may wrap to two lines rather than be cut.
class LogDoorStrip extends StatelessWidget {
  const LogDoorStrip({
    super.key,
    required this.firstLabel,
    required this.firstIcon,
    required this.onFirst,
    required this.secondLabel,
    required this.secondIcon,
    required this.onSecond,
  });
  final String firstLabel;
  final IconData firstIcon;
  final VoidCallback onFirst;
  final String secondLabel;
  final IconData secondIcon;
  final VoidCallback onSecond;

  Widget _button(String label, IconData icon, VoidCallback onTap) => OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: space3, vertical: space2)),
      );

  @override
  Widget build(BuildContext context) {
    final a = _button(firstLabel, firstIcon, onFirst);
    final b = _button(secondLabel, secondIcon, onSecond);
    if (MediaQuery.textScalerOf(context).scale(1) > logDoorStackScale) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [a, const SizedBox(height: space2), b]);
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [Expanded(child: a), const SizedBox(width: space2), Expanded(child: b)],
      ),
    );
  }
}
