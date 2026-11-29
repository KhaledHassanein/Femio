// "Ask femio": a chat whose answers come only from trusted sources (ADR-078 §1, ADR-079,
// ADR-090).
//
// Why it exists: she wants answers, not only articles, and the owner ruled the answers must come
// from trusted sources, not from a model's memory. Owner 2026-11-28: it should feel like the
// chat assistants she knows, with her questions and femio's answers in one thread, the box at
// the bottom, and a paperclip to add a photo from her gallery, take one, or add a file. Each
// question runs the same steps, all decided on the phone:
//   1. the safety rules run first (danger signs open help; birth control gets the fixed answer);
//   2. a file she added is read like "Read a report": on the phone with Gemini Nano, or in the
//      cloud only after her consent and a preview she approves (ADR-089); what was read joins
//      the search words, and she can check and save it to her record;
//   3. the bundled registry is searched on the phone (off the UI thread); a follow-up that
//      finds nothing alone is tried with the question before it; if nothing answers, femio
//      says "not covered" and shows trusted links and guides instead of guessing;
//   4. with Gemini Nano, the passages are summarised on the phone (ONLY_ON_DEVICE);
//   5. without Nano, and only if she switched Cloud boost on, a general question she approves
//      (a CloudSafeText) and the public passages may go to the hybrid call;
//   6. otherwise she reads the passages word for word. Every answer lists its sources.

import 'dart:io' show Platform;
import 'dart:isolate';

import 'package:flutter/material.dart';

import '../../app.dart';
import '../../data/assistant_channel.dart' show AssistantStatus, MethodChannelAssistant, OnDeviceModel;
import '../../data/assistant_gateway.dart';
import '../../data/document_source.dart' show maxPickedFiles;
import '../../data/library.dart';
import '../../data/profile.dart';
import '../../data/trusted_registry.dart';
import '../../domain/dates.dart';
import '../../domain/assistant/cloud_consent.dart';
import '../../domain/assistant/diagnosis.dart';
import '../../domain/assistant/guide_search.dart';
import '../../domain/assistant/redaction.dart';
import '../../domain/assistant/safety.dart';
import '../../domain/assistant/source_registry.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/femio_theme.dart';
import '../../theme/radii.dart';
import '../../theme/spacing.dart';
import '../../theme/type_sizes.dart';
import '../../widgets/notice_card.dart';
import '../record/scan_report.dart';
import 'ai_choices_wizard.dart' show AiMode, openAiChoicesWizard;
import 'ai_mode_chip.dart';
import 'answer_card.dart';
import 'ask_chat_widgets.dart';
import 'ask_turn.dart';
import 'assistant_scope.dart';
import 'attach_picker.dart';
import 'attachment_reading.dart';
import 'say_it_sheet.dart';
import 'stage_hints.dart';

enum _Stage { asking, confirming, working }

/// Long enough for the thinking dots to paint before the synchronous search starts.
const _paintPause = Duration(milliseconds: 50);

/// Height of the AI mode row under the Ask title: a chip plus its bottom gap.
const askModeBarHeight = 56.0;

/// How long the thread takes to scroll to the newest message.
const _scrollDuration = Duration(milliseconds: 300);

/// Names of results or medicines from her file added to the search words, at most.
const _maxReadTermsInSearch = 5;

/// Widget tests drive fake time, which a background isolate would escape; the app runs the
/// searches off the UI thread so the dots keep moving.
final bool _offMain = !Platform.environment.containsKey('FLUTTER_TEST');

/// Runs [work] on a background isolate in the app, inline in tests or if the isolate fails.
Future<T> _searchOffMain<T>(T Function() work) async {
  if (!_offMain) return work();
  try {
    return await Isolate.run(work);
  } on Object {
    return work();
  }
}

// Top-level so each closure captures only its arguments, never the screen's state.
Future<RegistryAnswer> _registryOffMain(String q, SourceRegistry registry, String? goal, String lang) =>
    _searchOffMain(() => searchRegistry(q, registry, goal: goal, lang: lang));

Future<List<GuideHit>> _guidesOffMain(String q, List<GuideText> texts) => _searchOffMain(() => searchGuides(q, texts));

/// Build 10 (owner: "never over 2 seconds"): the most the related guides may add to an answer;
/// past it the answer shows without them.
const _guidesBudget = Duration(milliseconds: 900);

/// The most the on-phone translation of a question may take before the search goes on without it.
const _translateBudget = Duration(milliseconds: 800);

/// Writes one timing line to the log ("femio-perf ask ..."): stage names and milliseconds only,
/// never her words, so a slow phone can be measured.
void _perf(String line) => debugPrint('femio-perf ask $line');

/// Wraps [s] in a left-to-right isolate (U+2066 … U+2069) so Arabic text around it does not
/// reorder its digits and dots.
String _ltrIsolate(String s) => '${String.fromCharCode(0x2066)}$s${String.fromCharCode(0x2069)}';

/// The Ask femio chat. [library] supplies the related guides; [controller] supplies her life
/// stage (for the safety rules and ranking), her Cloud boost choice and her documents.
class AskScreen extends StatefulWidget {
  const AskScreen({super.key, required this.controller, this.library, this.registry, this.today});
  final FemioController controller;
  final Library? library;

  /// The registry to search; tests pass one, the app loads the bundled file.
  final SourceRegistry? registry;

  /// Fixes the date in tests; the app reads the clock.
  final String? today;

  @override
  State<AskScreen> createState() => _AskScreenState();
}

class _AskScreenState extends State<AskScreen> {
  final _question = TextEditingController();
  final _outgoing = TextEditingController();
  final _scroll = ScrollController();
  final _turns = <AskTurn>[];

  /// One key per turn, so a finished answer can be scrolled into view from its question.
  final _turnKeys = <int, GlobalKey>{};
  _Stage _stage = _Stage.asking;
  List<ChatAttachment> _pending = const [];
  String _thinking = '';
  String _registryVersion = '';
  Map<String, Article> _articles = const {};
  int _round = 0;


  @override
  void dispose() {
    _question.dispose();
    _outgoing.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Profile? get _profile => widget.controller.profile;

  String _today() => widget.today ?? todayISO();

  bool get _canAsk => _stage == _Stage.asking;

  /// Scrolls the thread to its newest message once this frame is drawn.
  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(_scroll.position.maxScrollExtent, duration: _scrollDuration, curve: Curves.easeOutCubic);
    });
  }

  /// Brings [turn]'s question to the top once this frame is drawn, so the answer under it
  /// reads from its first line (scrolling to the very end hid the start of a long answer).
  void _toTurn(AskTurn turn) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _turnKeys[turn.round]?.currentContext;
      if (target == null || !target.mounted) return;
      Scrollable.ensureVisible(target, duration: _scrollDuration, curve: Curves.easeOutCubic);
    });
  }

  void _finish(AskTurn turn) {
    if (!mounted) return;
    setState(() {
      turn.done = true;
      _stage = _Stage.asking;
    });
    _toTurn(turn);
  }

  Future<void> _ask() async {
    final typed = _question.text.trim();
    final attachments = _pending;
    final hasFiles = attachments.isNotEmpty;
    if (typed.isEmpty && !hasFiles) return;
    final l = L10n.of(context);
    final gateway = AssistantScope.gatewayOf(context);
    final lang = Localizations.localeOf(context).languageCode;
    final profile = _profile;
    final question = typed.isEmpty ? l.chatAboutAttachment : typed;
    final turn = AskTurn(question: question, round: ++_round, attachments: attachments)
      ..signal = profile == null ? safetySignal(question, pregnant: false) : safetySignalFor(question, profile, _today())
      ..diagnosis = asksForDiagnosis(question);
    final previous = _turns.isEmpty ? null : _turns.last;
    setState(() {
      _turns.add(turn);
      _question.clear();
      _pending = const [];
      _thinking = hasFiles ? l.chatReading : l.askSearching;
      // The dots show at once: the searches below took seconds on a real phone, which read
      // as a frozen app (owner 2026-11-28).
      _stage = _Stage.working;
    });
    _toBottom();
    if (turn.signal != SafetySignal.none) {
      turn.guides = await _related(question, lang);
      return _finish(turn);
    }
    await Future<void>.delayed(_paintPause);
    var search = question;
    if (hasFiles && mounted) {
      final pages = await documentsPages(widget.controller, [for (final a in attachments) a.documentId]);
      if (!mounted) return;
      final reading = await readReportPages(context, widget.controller, pages: pages, today: _today());
      if (!mounted) return;
      turn.reading = reading;
      final names = {for (final line in reading.draft?.lines ?? const []) line.title}.take(_maxReadTermsInSearch);
      if (names.isNotEmpty) search = '$question ${names.join(' ')}';
      if (!reading.hasLines) {
        turn.note = _readingNote(l, reading, gateway.lastCloudFailure);
        // Without her own question there is nothing else to look up.
        if (typed.isEmpty) return _finish(turn);
      }
      setState(() => _thinking = l.askSearching);
    }
    // One pass: the trusted sources and the related guides are searched at the same time.
    final clock = Stopwatch()..start();
    final registry = widget.registry ?? await loadTrustedRegistry();
    _registryVersion = registry.version;
    final goal = profile?.goal.name;
    final both = await (_registryOffMain(search, registry, goal, lang), _related(search, lang)).wait;
    var found = both.$1;
    turn.guides = both.$2;
    _perf('search ${clock.elapsedMilliseconds}ms'); 
    if (found.notCovered && previous != null && previous.signal == SafetySignal.none) {
      // A follow-up ("and in pregnancy?") is read with the question before it.
      final joined = await _registryOffMain('${previous.question} $search', registry, goal, lang);
      if (!joined.notCovered) found = joined;
    }
    if (found.notCovered) {
      // The passages are in English: her words, translated on the phone, may find them.
      final english = await gateway.questionInEnglish(search, lang).timeout(_translateBudget, onTimeout: () => null);
      if (english != null) found = await _registryOffMain(english, registry, goal, lang);
    }
    turn.found = found;
    if (found.notCovered) return _beyondSources(turn, typed: typed, lang: lang);
    final status = await gateway.status();
    _perf('ready ${clock.elapsedMilliseconds}ms');
    if (status.canRunPrivate) {
      // Her own words may be read here: ONLY_ON_DEVICE, nothing leaves the phone.
      final parsed = (await gateway.answerOnPhone(search, found.passages, lang)).value;
      turn
        ..summary = parsed
        ..origin = parsed == null ? AnswerOrigin.verbatim : AnswerOrigin.onPhone
        ..nano4 = parsed != null && MethodChannelAssistant.lastOnDeviceModel == 'preview';
      return _finish(turn);
    }
    final boost = profile?.settings.cloud.allows(CloudPurpose.questions) ?? false;
    // Only her own typed words may go to Cloud boost. The test and medicine names read from an
    // attached report help the search on this phone but never join the cloud question, which
    // promises "nothing from your log" (audit, build 10).
    final safe = toCloudSafe(hasFiles ? typed : search);
    final paused = gateway.cloudPaused;
    if (!mounted) return;
    if (boost && status.canRunHybrid && safe != null && paused == null) {
      setState(() {
        _outgoing.text = safe.value;
        _stage = _Stage.confirming;
      });
      _toBottom();
      return;
    }
    // Owner 2026-11-27: she is told why the AI did not run, never left guessing.
    turn.note ??= boost && safe == null
        ? l.askAboutYouStays
        : boost && paused != null
            ? l.askCloudUnavailable(l.cloudCheckFailed(paused))
            : _whyNoAi(l, status, profile?.settings.assistantOn ?? true);
    turn.offerBoost = turn.note == l.askNoAiHere;
    _finish(turn);
  }

  /// femio's trusted sources do not cover [turn]'s question. With the AI on this phone, or with
  /// Cloud boost after she approves the outgoing words, the AI answers from general knowledge,
  /// shown labelled as not from femio's sources (ADR-091, owner 2026-11-29). Never for a
  /// question asking what she has (the fixed sentence stands) and never without her own words.
  /// The safety rules have already run.
  Future<void> _beyondSources(AskTurn turn, {required String typed, required String lang}) async {
    if (turn.diagnosis || typed.isEmpty) return _finish(turn);
    final l = L10n.of(context);
    final gateway = AssistantScope.gatewayOf(context);
    final profile = _profile;
    final status = await gateway.status();
    if (!mounted) return;
    if (status.canRunPrivate) {
      setState(() => _thinking = l.askWriting);
      turn
        ..aiAnswer = (await gateway.generalOnPhone(typed, lang)).value
        ..aiOrigin = AnswerOrigin.onPhone;
      return _finish(turn);
    }
    final boost = profile?.settings.cloud.allows(CloudPurpose.questions) ?? false;
    final safe = toCloudSafe(typed);
    if (boost && status.canRunHybrid && safe != null && gateway.cloudPaused == null) {
      turn.general = true;
      setState(() {
        _outgoing.text = safe.value;
        _stage = _Stage.confirming;
      });
      _toBottom();
      return;
    }
    turn.offerBoost = !boost && status.canRunHybrid && (profile?.settings.assistantOn ?? true);
    _finish(turn);
  }

  /// Why nothing could be read from her file, in her words.
  String _readingNote(L10n l, ReportReading r, String? cloudFailure) {
    if (r.noAi) return l.chatAttachNoAi;
    if (r.declined) return l.scanCloudDeclined;
    if (r.triedCloud && r.draft == null) {
      return cloudFailure == null || cloudFailure == 'other' || cloudFailure == 'empty'
          ? l.scanCloudFailed
          : l.askCloudUnavailable(l.cloudCheckFailed(cloudFailure));
    }
    return r.draft == null ? l.scanFailed : l.chatAttachNothing;
  }

  /// Sends the general question she approved, with the public passages, to the hybrid call.
  Future<void> _send() async {
    final l = L10n.of(context);
    final turn = _turns.last;
    final found = turn.found;
    if (found == null) return;
    final text = _outgoing.text.trim();
    final profile = _profile;
    final signal = profile == null ? safetySignal(text, pregnant: false) : safetySignalFor(text, profile, _today());
    if (signal != SafetySignal.none) {
      turn.signal = signal;
      return _finish(turn);
    }
    final safe = toCloudSafe(text);
    if (safe == null) {
      turn.note = l.askStillPersonal;
      return _finish(turn);
    }
    final gateway = AssistantScope.gatewayOf(context);
    final lang = Localizations.localeOf(context).languageCode;
    setState(() {
      _thinking = turn.general ? l.askWriting : l.askSearching;
      _stage = _Stage.working;
    });
    final consent = _profile?.settings.cloud ?? const CloudConsent();
    if (turn.general) {
      final general = await gateway.generalWithBoost(safe, lang, consent);
      turn
        ..aiAnswer = general.value
        ..aiOrigin = general.ranOn == RanOn.cloud ? AnswerOrigin.cloud : AnswerOrigin.onPhone;
      // A refusal is the model working; only a failed call needs a word.
      final why = gateway.lastCloudFailure;
      if (general.value == null && why != null && why != 'other' && why != 'empty') {
        turn.note = l.askCloudUnavailable(l.cloudCheckFailed(why));
      }
      return _finish(turn);
    }
    final result = await gateway.answerWithBoost(safe, found.passages, lang, consent);
    final parsed = result.value;
    turn
      ..summary = parsed
      ..origin = parsed == null ? AnswerOrigin.verbatim : (result.ranOn == RanOn.cloud ? AnswerOrigin.cloud : AnswerOrigin.onPhone)
      ..nano4 = parsed != null && result.ranOn != RanOn.cloud && MethodChannelAssistant.lastOnDeviceModel == 'preview';
    if (parsed == null) {
      final why = gateway.lastCloudFailure;
      turn.note = why == null || why == 'other' || why == 'empty' ? l.askModelFellBack : l.askCloudUnavailable(l.cloudCheckFailed(why));
    }
    _finish(turn);
  }

  /// Shows the passages word for word instead of sending anything.
  void _skipCloud() => _finish(_turns.last);

  /// Why no model summarised this answer, in her words: the AI is off, Gemini Nano is not
  /// on this phone (or not downloaded yet), or Cloud boost is off.
  String _whyNoAi(L10n l, AssistantStatus status, bool aiOn) {
    if (!aiOn) return l.askAiOffNote;
    return switch (status.onDevice) {
      OnDeviceModel.downloadable || OnDeviceModel.downloading => l.askNanoNotReady,
      OnDeviceModel.needsUpdate => l.askNanoNeedsUpdate,
      _ => l.askNoAiHere,
    };
  }

  /// Opens the AI choices at Cloud boost; once she saves it, her last question runs again so
  /// the summary she asked for appears without retyping.
  Future<void> _turnOnBoost() async {
    final saved = await openAiChoicesWizard(context, widget.controller, start: AiMode.cloud);
    if (!mounted || !saved || _turns.isEmpty) return;
    if (!(widget.controller.profile?.settings.cloud.allows(CloudPurpose.questions) ?? false)) return;
    final last = _turns.removeLast();
    setState(() {
      _question.text = last.attachments.isNotEmpty && last.question == L10n.of(context).chatAboutAttachment ? '' : last.question;
      _pending = last.attachments;
    });
    await _ask();
  }

  /// The guides related to [q] in her language. Parsing and plain text are ready from app
  /// start (HomeShell warms the library); past [_guidesBudget] the answer goes on without them.
  Future<List<GuideHit>> _related(String q, String lang) async {
    final library = widget.library;
    if (library == null) return const [];
    try {
      final articles = await library.articles(lang);
      _articles = {for (final a in articles) a.slug: a};
      final texts = await library.guideTexts(lang);
      return await _guidesOffMain(q, texts).timeout(_guidesBudget, onTimeout: () => const []);
    } on Object {
      return const [];
    }
  }

  /// Removes one picked file before she sends it. Picking had already saved it to My
  /// documents, so "Remove" deletes that copy too: she removed it, so it is not kept
  /// (audit, build 10).
  Future<void> _removePending(ChatAttachment pending) async {
    setState(() => _pending = [for (final a in _pending) if (a.documentId != pending.documentId) a]);
    await widget.controller.documents.delete(pending.documentId);
  }

  /// Adds reports, prescriptions or results from her camera, photo library or files (several
  /// at once). Each is kept in My documents on the phone and waits in the box until she sends.
  Future<void> _attach() async {
    final added = await addAttachments(context, widget.controller, room: maxPickedFiles - _pending.length);
    if (!mounted || added.isEmpty) return;
    setState(() => _pending = [..._pending, ...added]);
  }

  /// Opens the check-and-save screen with what femio already read from [turn]'s file.
  void _saveReading(AskTurn turn) => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => ScanDraftScreen(
          controller: widget.controller,
          documentId: turn.attachments.first.documentId,
          moreDocumentIds: [for (final a in turn.attachments.skip(1)) a.documentId],
          today: _today(),
          initial: turn.reading,
        ),
      ));

  void _newChat() => setState(() {
        _turns.clear();
        _turnKeys.clear();
        _stage = _Stage.asking;
        _pending = const [];
        _question.clear();
      });

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = Theme.of(context).textTheme;
    final last = _turns.isEmpty ? null : _turns.last;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.askTitle),
        actions: [
          if (_turns.isNotEmpty && _canAsk)
            IconButton(tooltip: l.chatNew, onPressed: _newChat, icon: const Icon(Icons.add_comment_outlined)),
        ],
        // Build 9: how femio uses AI, changeable here, not only in Settings.
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(askModeBarHeight),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(space4, 0, space4, space2),
            child: Align(alignment: AlignmentDirectional.centerStart, child: AiModeChip(controller: widget.controller)),
          ),
        ),
      ),
      body: SafeArea(
        bottom: false,
        // A plain column, not a lazy list: a thread is short, and the exact height lets it
        // scroll to the newest message (a lazy list's estimate left it past the end).
        child: SingleChildScrollView(
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(space5, space3, space5, space6),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (_turns.isEmpty) ..._emptyState(l, t),
            for (final turn in _turns)
              AskTurnView(
                key: _turnKeys.putIfAbsent(turn.round, GlobalKey.new),
                turn: turn,
                controller: widget.controller,
                articles: _articles,
                today: _today(),
                library: widget.library,
                onTurnOnBoost: identical(turn, last) && _canAsk ? _turnOnBoost : null,
                onSaveReading: turn.attachments.isEmpty ? null : () => _saveReading(turn),
              ),
            if (_stage == _Stage.confirming) ..._confirm(l, t),
            if (_stage == _Stage.working) ThinkingRow(label: _thinking),
            if (last != null && last.done && _registryVersion.isNotEmpty) ...[
              const SizedBox(height: space4),
              // The version is Latin digits and dots; isolate it so Arabic text does not reorder it.
              Text(l.askRegistryVersion(_ltrIsolate(_registryVersion)), style: t.bodySmall),
            ],
          ]),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: ChatComposer(
          text: _question,
          hint: _turns.isEmpty ? l.chatAskHint : l.chatFollowUpHint,
          enabled: _canAsk,
          onSend: _ask,
          onAttach: _attach,
          pending: _pending,
          onRemovePending: _removePending,
        ),
      ),
    );
  }

  /// The empty chat, as chat assistants open: what femio does, then one-tap starters for her
  /// stage, a file, or logging in her words (UI/UX audit 2026-11-29: no blank page).
  List<Widget> _emptyState(L10n l, TextTheme t) {
    final p = context.palette;
    final starters = askStartersFor(l, hintStage(_profile));
    return [
      Text(l.askIntro, style: t.bodyMedium?.copyWith(color: p.textMuted)),
      const SizedBox(height: space5),
      Semantics(header: true, child: Text(l.askStartersTitle, style: t.titleSmall)),
      const SizedBox(height: space2),
      for (final q in starters)
        Padding(
          padding: const EdgeInsets.only(bottom: space2),
          child: _StarterRow(icon: Icons.chat_bubble_outline_rounded, label: q, onTap: _canAsk ? () => _askStarter(q) : null),
        ),
      _StarterRow(icon: Icons.add_photo_alternate_outlined, label: l.chatStarterAttach, onTap: _canAsk ? _attach : null),
      const SizedBox(height: space2),
      _StarterRow(
        icon: Icons.edit_note_rounded,
        label: l.chatLogButton,
        onTap: _canAsk ? () => showSayItSheet(context, controller: widget.controller, date: _today()) : null,
      ),
    ];
  }

  /// Sends a starter question as if she had typed it.
  Future<void> _askStarter(String question) {
    _question.text = question;
    return _ask();
  }

  /// The Cloud boost step: exactly what will be sent, editable, with Send or read the sources.
  List<Widget> _confirm(L10n l, TextTheme t) {
    final general = _turns.isNotEmpty && _turns.last.general;
    return [
        const SizedBox(height: space4),
        NoticeCard(tone: NoticeTone.quiet, heading: l.askBoostHeading, body: general ? l.askGeneralConfirm : l.askBoostConfirm),
        const SizedBox(height: space3),
        Text(general ? l.askWillSendGeneral : l.askWillSend, style: t.titleSmall),
        const SizedBox(height: space2),
        TextField(
          controller: _outgoing,
          minLines: 1,
          maxLines: 4,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        const SizedBox(height: space2),
        PrivacyRow(text: general ? l.askGeneralPrivacy : l.askCloudPrivacy),
        const SizedBox(height: space3),
        FilledButton.icon(onPressed: _send, icon: const Icon(Icons.cloud_outlined), label: Text(l.askSend)),
        const SizedBox(height: space2),
        OutlinedButton(onPressed: _skipCloud, child: Text(general ? l.askGeneralSkip : l.askReadSourcesInstead)),
      ];
  }
}

/// One full-width starter in the empty chat: an icon and a question she can tap to send.
class _StarterRow extends StatelessWidget {
  const _StarterRow({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      child: Material(
        color: p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          side: BorderSide(color: p.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(radiusMd),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: minTapTarget),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(space3, space2, space3, space2),
              child: Row(children: [
                Icon(icon, size: iconSizeInline, color: p.primary),
                const SizedBox(width: space3),
                Expanded(child: Text(label, style: t.bodyMedium)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
