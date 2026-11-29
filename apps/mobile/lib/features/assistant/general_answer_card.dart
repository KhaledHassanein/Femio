// The answer femio's AI writes when the trusted sources do not cover her question (ADR-091,
// owner 2026-11-29).
//
// Why it exists: an honest "not covered" left her with nothing on questions the AI could answer
// in general terms. This card shows such an answer only with its label (not from femio's
// trusted sources), who wrote it, the AI's limits, and a way to report it (Play AI-generated
// content policy), so it is never mistaken for a sourced answer.

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/femio_theme.dart';
import '../../theme/radii.dart';
import '../../theme/spacing.dart';
import '../../theme/type_sizes.dart';
import 'answer_card.dart' show AnswerOrigin;
import 'report_answer_sheet.dart';

/// One AI answer from general knowledge. [origin] says whether Gemini Nano wrote it on her phone
/// or Google's cloud AI did (Cloud boost).
class GeneralAnswerCard extends StatelessWidget {
  const GeneralAnswerCard({super.key, required this.text, required this.origin});
  final String text;
  final AnswerOrigin origin;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final p = context.palette;
    final t = Theme.of(context).textTheme;
    final writer = origin == AnswerOrigin.cloud ? l.askAiAnswerCloud : l.askAiAnswerOnPhone;
    return Padding(
      padding: const EdgeInsets.only(top: space4),
      child: Container(
        padding: const EdgeInsets.all(space4),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(radiusMd),
          border: Border.all(color: p.border),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.auto_awesome_outlined, size: iconSizeInline, color: p.primary),
            const SizedBox(width: space1h),
            Expanded(child: Text(l.askAiAnswerLabel, style: t.labelMedium)),
          ]),
          const SizedBox(height: space1),
          Text(writer, style: t.bodySmall?.copyWith(color: p.textMuted)),
          const SizedBox(height: space3),
          SelectableText(text, style: t.bodyLarge),
          const SizedBox(height: space3),
          Text(l.askAiAnswerDisclaimer, style: t.bodySmall),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: () => showReportAnswerSheet(context, answer: text, origin: writer),
              icon: const Icon(Icons.outlined_flag_rounded, size: iconSizeInline),
              label: Text(l.reportAnswer),
            ),
          ),
        ]),
      ),
    );
  }
}
