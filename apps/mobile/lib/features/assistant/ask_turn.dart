// One exchange in the Ask femio chat: what she asked (and the file she added), and everything
// femio answered (ADR-079, ADR-090).
//
// Why it exists: the chat keeps every exchange on screen, so each one needs its own state and
// its own view. The model (AskTurn) is filled by ask_screen.dart, which owns every decision; the
// view (AskTurnView) only lays out the cards the single-answer screen used to show, in order:
// safety notice, "only a clinician can tell", what femio read from her file, why the AI did not
// run, "not covered", the answer with its sources, read-more links, save prompt, guides.

import 'package:flutter/material.dart';

import '../../app.dart';
import '../../data/library.dart';
import '../../domain/assistant/guide_search.dart';
import '../../domain/assistant/prompts.dart';
import '../../domain/assistant/safety.dart';
import '../../domain/assistant/source_registry.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/femio_theme.dart';
import '../../theme/spacing.dart';
import '../../widgets/notice_card.dart';
import '../learn/article_screen.dart';
import 'answer_card.dart';
import 'ask_chat_widgets.dart';
import 'attachment_reading.dart';
import 'general_answer_card.dart';
import 'safety_notice.dart';
import 'save_to_record_card.dart';
import 'visit_summary_screen.dart';

/// One question and femio's answer to it. Fields are set as the answer is built.
class AskTurn {
  AskTurn({required this.question, required this.round, this.attachments = const []});

  /// Her words as shown in her bubble.
  final String question;

  /// A counter that gives each answer a fresh save prompt.
  final int round;

  /// The files she added with this question, in the order she added them.
  final List<ChatAttachment> attachments;

  SafetySignal signal = SafetySignal.none;

  /// She asked whether she has a condition (R7.14): the fixed sentence comes first.
  bool diagnosis = false;

  /// Why the AI did not run, or what happened to her file, in her words.
  String? note;

  /// The note says Cloud boost is off on a phone without on-phone AI: offer to turn it on.
  bool offerBoost = false;

  /// What femio read from her file.
  ReportReading? reading;

  RegistryAnswer? found;
  CitedAnswer? summary;
  AnswerOrigin origin = AnswerOrigin.verbatim;

  /// Waiting for Cloud boost to answer beyond the sources (ADR-091), not to summarise them.
  bool general = false;

  /// The AI's answer from general knowledge when the sources did not cover the question.
  String? aiAnswer;
  AnswerOrigin aiOrigin = AnswerOrigin.onPhone;

  /// True when Gemini Nano 4 wrote this turn's answer. Taken when the answer arrives, so a
  /// later answer from another model never relabels this one (audit, build 10).
  bool nano4 = false;
  List<GuideHit> guides = const [];

  /// True once femio has finished answering.
  bool done = false;
}

/// Lays out one [turn]. [onTurnOnBoost] is shown under the note when the turn offers Cloud
/// boost; [onSaveReading] opens the check-and-save screen for what femio read.
class AskTurnView extends StatelessWidget {
  const AskTurnView({
    super.key,
    required this.turn,
    required this.controller,
    required this.articles,
    required this.today,
    this.library,
    this.onTurnOnBoost,
    this.onSaveReading,
  });

  final AskTurn turn;
  final FemioController controller;
  final Map<String, Article> articles;
  final String today;
  final Library? library;
  final VoidCallback? onTurnOnBoost;
  final VoidCallback? onSaveReading;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final p = context.palette;
    final t = Theme.of(context).textTheme;
    final found = turn.found;
    final lines = turn.reading?.draft?.lines ?? const [];
    final answered = turn.done;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      ChatEnter(child: ChatQuestionBubble(text: turn.question, attachments: turn.attachments)),
      if (turn.signal != SafetySignal.none) ...[
        const SizedBox(height: space4),
        SafetyNotice(signal: turn.signal, library: library),
      ],
      if (turn.diagnosis && answered) ...[
        const SizedBox(height: space4),
        NoticeCard(
          tone: NoticeTone.caution,
          icon: Icons.medical_information_outlined,
          heading: l.askDiagnosisHeading,
          body: l.askDiagnosisBody,
        ),
      ],
      if (lines.isNotEmpty && onSaveReading != null)
        ChatEnter(child: ChatReadCard(lines: lines, cloud: turn.reading!.cloud, onSave: onSaveReading!)),
      if (turn.note != null && answered) ...[
        const SizedBox(height: space4),
        NoticeCard(tone: NoticeTone.quiet, heading: l.askTitle, body: turn.note!),
        if (turn.offerBoost && onTurnOnBoost != null) ...[
          const SizedBox(height: space3),
          OutlinedButton.icon(onPressed: onTurnOnBoost, icon: const Icon(Icons.cloud_outlined), label: Text(l.askTurnOnBoost)),
        ],
      ],
      if (answered && found != null && found.notCovered) ...[
        if (turn.aiAnswer != null)
          ChatEnter(child: GeneralAnswerCard(text: turn.aiAnswer!, origin: turn.aiOrigin))
        else ...[
          const SizedBox(height: space4),
          NoticeCard(tone: NoticeTone.caution, heading: l.askNotCoveredHeading, body: l.askNotCovered),
          // ADR-091: an AI answer is possible with Cloud boost; she is told, never left guessing.
          if (turn.offerBoost && turn.note == null && onTurnOnBoost != null) ...[
            const SizedBox(height: space2),
            Text(l.askNotCoveredBoost, style: t.bodySmall),
            const SizedBox(height: space2),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(onPressed: onTurnOnBoost, icon: const Icon(Icons.cloud_outlined), label: Text(l.askTurnOnBoost)),
            ),
          ],
        ],
        // R8.27: what femio cannot answer is often worth asking at a visit.
        if (controller.profile != null) ...[
          const SizedBox(height: space2),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => VisitSummaryScreen(controller: controller, today: today, initialWorry: turn.question),
              )),
              icon: const Icon(Icons.assignment_outlined),
              label: Text(l.askVisitPack),
            ),
          ),
        ],
      ],
      if (answered && found != null && !found.notCovered)
        ChatEnter(child: AnswerCard(answer: found, summary: turn.summary, origin: turn.origin, nano4: turn.nano4)),
      if (answered && found != null && found.links.isNotEmpty) LinksBlock(links: found.links),
      // Offered once the answer is shown; nothing is written until she ticks and taps Save.
      if (answered && found != null && turn.signal == SafetySignal.none)
        SaveToRecordCard(
          key: ValueKey('save-${turn.round}'),
          controller: controller,
          question: turn.question,
          answerText: found.notCovered
              ? null
              : (turn.summary?.text ?? (found.passages.isEmpty ? null : found.passages.first.text)),
          today: today,
        ),
      if (turn.guides.isNotEmpty && (answered || turn.signal != SafetySignal.none)) ...[
        const SizedBox(height: space5),
        Semantics(header: true, child: Text(l.askRelatedGuides, style: t.titleMedium)),
        for (final g in turn.guides)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.menu_book_rounded, color: p.primary),
            title: Text(g.guide.title),
            subtitle: Text(g.guide.excerpt, maxLines: 2, overflow: TextOverflow.ellipsis),
            onTap: articles[g.guide.slug] == null
                ? null
                : () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => ArticleScreen(article: articles[g.guide.slug]!)),
                    ),
          ),
      ],
    ]);
  }
}
