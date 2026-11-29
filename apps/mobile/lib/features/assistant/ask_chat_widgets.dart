// The pieces of the Ask femio chat (owner 2026-11-28, ADR-090): her message bubble, the
// thinking dots, the "What femio read" card for a picture or file she added, the composer
// pinned at the bottom, and the sheet that adds a report, prescription or result.
//
// Why it exists: the owner asked for a chat like the assistants he uses, where she can add a
// photo from her gallery, take one, or add a file, then ask about it. These widgets only show
// things; every decision (safety rules, search, what may leave the phone) stays in
// ask_screen.dart and the gateway.

import 'package:flutter/material.dart';

import '../../domain/assistant/record_draft.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/femio_theme.dart';
import '../../theme/radii.dart';
import '../../theme/spacing.dart';
import '../../theme/type_sizes.dart';
import '../record/draft_lines.dart' show draftLineSummary;
import 'attach_picker.dart';
import 'mic_button.dart';

export 'attach_picker.dart' show AttachSource, ChatAttachment;

/// One full beat of the thinking dots.
const _thinkingBeat = Duration(milliseconds: 1200);

/// How long a new message takes to fade and slide in.
const chatEnterDuration = Duration(milliseconds: 280);

/// The side of an attachment's thumbnail.
const _thumbSide = 44.0;

/// How many lines "What femio read" shows before "and N more".
const _readPreviewLines = 6;

/// Fades and slides [child] in once, the first time it is built.
class ChatEnter extends StatelessWidget {
  const ChatEnter({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: chatEnterDuration,
        curve: Curves.easeOutCubic,
        builder: (_, v, c) => Opacity(
          opacity: v,
          child: Transform.translate(offset: Offset(0, (1 - v) * space3), child: c),
        ),
        child: child,
      );
}

/// Her message, at the end side, with the files she added above her words.
class ChatQuestionBubble extends StatelessWidget {
  const ChatQuestionBubble({super.key, required this.text, this.attachments = const []});
  final String text;
  final List<ChatAttachment> attachments;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = Theme.of(context).textTheme;
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.8),
        child: Container(
          margin: const EdgeInsets.only(top: space4),
          padding: const EdgeInsets.symmetric(horizontal: space4, vertical: space3),
          decoration: BoxDecoration(
            color: p.primarySoft,
            borderRadius: const BorderRadiusDirectional.only(
              topStart: Radius.circular(radiusLg),
              topEnd: Radius.circular(radiusLg),
              bottomStart: Radius.circular(radiusLg),
              bottomEnd: Radius.circular(space1),
            ),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            for (final a in attachments) ...[
              AttachmentChip(attachment: a),
              const SizedBox(height: space2),
            ],
            Text(text, style: t.bodyLarge?.copyWith(color: p.primarySoftText)),
          ]),
        ),
      ),
    );
  }
}

/// A small card for a file: its picture (or a document icon) and its name.
class AttachmentChip extends StatelessWidget {
  const AttachmentChip({super.key, required this.attachment, this.onRemove});
  final ChatAttachment attachment;

  /// Shown as a close button while the file is waiting to be sent.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final p = context.palette;
    final t = Theme.of(context).textTheme;
    final thumb = attachment.thumbnail;
    return Container(
      padding: const EdgeInsets.all(space1h),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(radiusMd),
        border: Border.all(color: p.border),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(radiusMd / 2),
          child: SizedBox.square(
            dimension: _thumbSide,
            child: thumb == null
                ? ColoredBox(color: p.surfaceSunken, child: Icon(Icons.picture_as_pdf_outlined, color: p.primary))
                : Image.memory(
                    thumb,
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    // Decoded at thumbnail size: a 12 MP photo decoded in full for a 48 px chip
                    // spiked memory and stuttered the chat (audit 3d).
                    cacheWidth: (_thumbSide * MediaQuery.devicePixelRatioOf(context)).round(),
                  ),
          ),
        ),
        const SizedBox(width: space2),
        Flexible(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(attachment.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.labelLarge),
            Text(l.chatAttachKept, style: t.bodySmall?.copyWith(color: p.textMuted)),
          ]),
        ),
        if (onRemove != null)
          IconButton(
            tooltip: l.chatAttachRemove,
            visualDensity: VisualDensity.compact,
            onPressed: onRemove,
            icon: Icon(Icons.close_rounded, color: p.textMuted),
          ),
      ]),
    );
  }
}

/// Three dots that rise in turn, with what femio is doing now.
class ThinkingRow extends StatefulWidget {
  const ThinkingRow({super.key, required this.label});
  final String label;

  @override
  State<ThinkingRow> createState() => _ThinkingRowState();
}

class _ThinkingRowState extends State<ThinkingRow> with SingleTickerProviderStateMixin {
  late final AnimationController _beat = AnimationController(vsync: this, duration: _thinkingBeat)..repeat();

  @override
  void dispose() {
    _beat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      liveRegion: true,
      label: widget.label,
      child: Padding(
        padding: const EdgeInsets.only(top: space4),
        child: Row(children: [
          AnimatedBuilder(
            animation: _beat,
            builder: (_, _) => Row(children: [
              for (var i = 0; i < 3; i++)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: space1),
                  child: Transform.translate(
                    offset: Offset(0, -space1 * _rise((_beat.value - i * 0.18) % 1)),
                    child: Container(
                      width: space2,
                      height: space2,
                      decoration: BoxDecoration(color: p.primary, shape: BoxShape.circle),
                    ),
                  ),
                ),
            ]),
          ),
          const SizedBox(width: space2),
          Flexible(child: ExcludeSemantics(child: Text(widget.label, style: Theme.of(context).textTheme.bodyMedium))),
        ]),
      ),
    );
  }

  /// A soft bump in the first half of the beat, still in the second.
  static double _rise(double t) => t < 0.5 ? (1 - (2 * t - 1) * (2 * t - 1)) : 0;
}

/// What femio read from her file, with one button to check and save it to her record.
class ChatReadCard extends StatelessWidget {
  const ChatReadCard({super.key, required this.lines, required this.cloud, required this.onSave});
  final List<DraftLine> lines;

  /// Google's cloud AI read it (ADR-089); otherwise the AI on this phone did.
  final bool cloud;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final p = context.palette;
    final t = Theme.of(context).textTheme;
    final shown = lines.take(_readPreviewLines).toList();
    return Container(
      margin: const EdgeInsets.only(top: space4),
      padding: const EdgeInsets.all(space4),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(radiusMd),
        border: Border.all(color: p.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.document_scanner_outlined, size: iconSizeInline, color: p.primary),
          const SizedBox(width: space1h),
          Expanded(child: Text(l.chatReadTitle(lines.length), style: t.labelLarge)),
        ]),
        const SizedBox(height: space2),
        for (final line in shown)
          Padding(
            padding: const EdgeInsets.only(bottom: space1),
            child: Text('• ${line.title}: ${draftLineSummary(l, line)}', style: t.bodyMedium),
          ),
        if (lines.length > shown.length) Text(l.chatReadMore(lines.length - shown.length), style: t.bodySmall),
        const SizedBox(height: space2),
        Text(cloud ? l.scanCloudNote : l.scanPrivateNote, style: t.bodySmall?.copyWith(color: p.textMuted)),
        const SizedBox(height: space2),
        FilledButton.tonalIcon(
          onPressed: onSave,
          icon: const Icon(Icons.fact_check_outlined),
          label: Text(l.chatReadSave),
        ),
      ]),
    );
  }
}

/// The box pinned at the bottom, laid out like the chat assistants she knows: the files waiting
/// to be sent, her words, then "+" (add a photo or file) beside the mic inside one rounded box,
/// and a round Send button. [onAttach] opens the add sheet; [enabled] greys it out while femio
/// works. The same box serves Ask femio everywhere (owner 2026-11-29).
class ChatComposer extends StatelessWidget {
  const ChatComposer({
    super.key,
    required this.text,
    required this.hint,
    required this.enabled,
    required this.onSend,
    required this.onAttach,
    this.pending = const [],
    this.onRemovePending,
  });

  final TextEditingController text;
  final String hint;
  final bool enabled;
  final VoidCallback onSend;
  final VoidCallback onAttach;
  final List<ChatAttachment> pending;

  /// Removes one waiting file; null hides the close buttons.
  final void Function(ChatAttachment)? onRemovePending;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final p = context.palette;
    final t = Theme.of(context).textTheme;
    return Material(
      color: p.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(space3, space2, space3, space2),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: p.surfaceSunken,
                  borderRadius: BorderRadius.circular(radiusLg),
                  border: Border.all(color: p.border),
                ),
                padding: const EdgeInsetsDirectional.fromSTEB(space2, space1, space1, space1),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (pending.isNotEmpty)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.only(top: space1, bottom: space1),
                      child: Row(children: [
                        for (final a in pending)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: space2),
                            child: AttachmentChip(
                              attachment: a,
                              onRemove: enabled && onRemovePending != null ? () => onRemovePending!(a) : null,
                            ),
                          ),
                      ]),
                    ),
                  Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Expanded(
                      child: TextField(
                        controller: text,
                        minLines: 1,
                        maxLines: 6,
                        enabled: enabled,
                        style: t.bodyLarge?.copyWith(color: p.text),
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => onSend(),
                        decoration: InputDecoration(
                          hintText: hint,
                          isDense: true,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsetsDirectional.fromSTEB(space2, space3, space1, space3),
                        ),
                      ),
                    ),
                    AttachButton(onPressed: enabled ? onAttach : null),
                    MicButton(controller: text, enabled: enabled),
                  ]),
                ]),
              ),
            ),
            const SizedBox(width: space2),
            Padding(
              padding: const EdgeInsets.only(bottom: space1),
              child: IconButton.filled(
                tooltip: l.chatSend,
                onPressed: enabled ? onSend : null,
                icon: const Icon(Icons.arrow_upward_rounded),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
