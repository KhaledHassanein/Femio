// The pregnancy warning signs as a card she can scan: one short line, the sourced symptoms as
// bullets, then where to go (UI/UX audit 2026-11-29).
//
// Why it exists: the reviewed sentence (`pregRedFlagsBody`) names sixteen signs in one
// 106-word sentence, unreadable for someone anxious or unwell. The symptoms here are the same
// reviewed list (lib/domain/red_flags.dart, ARB labels), in the same order; the lead and the
// closing lines are the sentence's own first and last parts. Nothing is added or dropped.

import 'package:flutter/material.dart';

import '../../domain/red_flags.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/femio_theme.dart';
import '../../theme/radii.dart';
import '../../theme/spacing.dart';

/// The label of one warning sign: the ARB files hold the words, this maps the enum.
String redFlagLabel(L10n l, RedFlagSymptom symptom) => switch (symptom) {
      RedFlagSymptom.headache => l.redFlagHeadache,
      RedFlagSymptom.vision => l.redFlagVision,
      RedFlagSymptom.dizziness => l.redFlagDizziness,
      RedFlagSymptom.fever => l.redFlagFever,
      RedFlagSymptom.chestPain => l.redFlagChestPain,
      RedFlagSymptom.nausea => l.redFlagNausea,
      RedFlagSymptom.bellyPain => l.redFlagBellyPain,
      RedFlagSymptom.fluid => l.redFlagFluid,
      RedFlagSymptom.limb => l.redFlagLimb,
      RedFlagSymptom.tiredness => l.redFlagTiredness,
      RedFlagSymptom.harmThoughts => l.redFlagHarmThoughts,
      RedFlagSymptom.upperAbdomen => l.redFlagUpperAbdomen,
      RedFlagSymptom.swelling => l.redFlagSwelling,
      RedFlagSymptom.breathing => l.redFlagBreathing,
      RedFlagSymptom.bleeding => l.redFlagBleeding,
      RedFlagSymptom.movements => l.redFlagMovements,
    };

/// The urgent card: heading, "Seek care now if you have any of these:", the signs, where to go.
class RedFlagsCard extends StatelessWidget {
  const RedFlagsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final p = context.palette;
    final t = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(space4h),
        decoration: BoxDecoration(
          color: p.dangerSoft,
          borderRadius: BorderRadius.circular(radiusMd),
          border: Border.all(color: p.dangerBorder),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Semantics(header: true, child: Text(l.pregRedFlagsHeading, style: t.titleMedium?.copyWith(color: p.dangerText))),
          const SizedBox(height: space2),
          Text(l.redFlagsLead, style: t.bodyMedium?.copyWith(color: p.dangerText, fontWeight: FontWeight.w600)),
          const SizedBox(height: space2),
          for (final s in RedFlagSymptom.values)
            Padding(
              padding: const EdgeInsets.only(bottom: space1),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: space2, end: space2),
                  child: Container(
                    width: space1h,
                    height: space1h,
                    decoration: BoxDecoration(color: p.dangerText, shape: BoxShape.circle),
                  ),
                ),
                Expanded(child: Text(redFlagLabel(l, s), style: t.bodyMedium?.copyWith(color: p.dangerText))),
              ]),
            ),
          const SizedBox(height: space2),
          Text(l.redFlagsWhere, style: t.bodyMedium?.copyWith(color: p.dangerText)),
        ]),
      ),
    );
  }
}
