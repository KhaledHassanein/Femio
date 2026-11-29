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
import 'package:intl/intl.dart' show DateFormat;

import '../../app.dart';
import '../../data/assistant_channel.dart' show AssistantStatus, MethodChannelAssistant, OnDeviceModel;
import '../../data/assistant_gateway.dart';
import '../../data/library.dart';
import '../../data/profile.dart';
import '../../data/record_documents.dart';
import '../../data/trusted_registry.dart';
import '../../domain/dates.dart';
import '../../domain/assistant/cloud_consent.dart';
import '../../domain/assistant/diagnosis.dart';
import '../../domain/assistant/guide_search.dart';
import '../../domain/assistant/redaction.dart';
import '../../domain/assistant/safety.dart';
import '../../domain/assistant/source_registry.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/spacing.dart';
import '../../widgets/notice_card.dart';
import '../record/scan_report.dart';
import 'ai_choices_wizard.dart' show AiMode, openAiChoicesWizard;
import 'ai_mode_chip.dart';
import 'answer_card.dart';
import 'ask_chat_widgets.dart';
import 'ask_turn.dart';
import 'assistant_scope.dart';
import 'attachment_reading.dart';
import 'say_it_sheet.dart';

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
  ChatAttachment? _pending;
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
    final attachment = _pending;
    if (typed.isEmpty && attachment == null) return;
    final l = L10n.of(context);
    final gateway = AssistantScope.gatewayOf(context);
    final lang = Localizations.localeOf(context).languageCode;
    final profile = _profile;
    final question = typed.isEmpty ? l.chatAboutAttachment : typed;
    final turn = AskTurn(question: question, round: ++_round, attachment: attachment)
      ..signal = profile == null ? safetySignal(question, pregnant: false) : safetySignalFor(question, profile, _today())
      ..diagnosis = asksForDiagnosis(question);
    final previous = _turns.isEmpty ? null : _turns.last;
    setState(() {
      _turns.add(turn);
      _question.clear();
      _pending = null;
      _thinking = attachment == null ? l.askSearching : l.chatReading;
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
    if (attachment != null && mounted) {
      final pages = await documentPages(widget.controller, attachment.documentId);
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
    if (found.notCovered) return _finish(turn);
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
    final safe = toCloudSafe(attachment == null ? search : typed);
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
      _thinking = l.askSearching;
      _stage = _Stage.working;
    });
    final consent = _profile?.settings.cloud ?? const CloudConsent();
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
      _question.text = last.attachment != null && last.question == L10n.of(context).chatAboutAttachment ? '' : last.question;
      _pending = last.attachment;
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

  /// Adds a report, prescription or result from her gallery, camera or files. It is kept in My
  /// documents on the phone and waits in the box until she sends her question.
  /// Removes the picked file before she sends it. Picking had already saved it to My
  /// documents, so "Remove" deletes that copy too: she removed it, so it is not kept
  /// (audit, build 10).
  Future<void> _removePending() async {
    final pending = _pending;
    if (pending == null) return;
    setState(() => _pending = null);
    await widget.controller.documents.delete(pending.documentId);
  }

  Future<void> _attach() async {
    final l = L10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final source = await pickAttachSource(context);
    if (source == null) return;
    final files = widget.controller.deviceFiles;
    final picked = await switch (source) {
      AttachSource.gallery => files.pickFromGallery(),
      AttachSource.camera => files.takePhoto(),
      AttachSource.file => files.pickFile(),
    };
    if (picked == null || !mounted) return;
    if (picked.tooLarge) {
      messenger.showSnackBar(SnackBar(content: Text(l.recDocsTooLarge)));
      return;
    }
    final name = picked.name.isNotEmpty ? picked.name : l.recDocsPhotoName(DateFormat.yMMMd(l.localeName).add_Hm().format(DateTime.now()));
    final result = await widget.controller.documents.add(picked.bytes, name, mime: picked.mime);
    final added = result.attachment;
    if (!mounted) return;
    if (added == null) {
      messenger.showSnackBar(SnackBar(
        content: Text(switch (result.failure!) {
          AddDocumentFailure.tooLarge => l.recDocsTooLarge,
          AddDocumentFailure.unsupportedType => l.recDocsUnsupported,
          AddDocumentFailure.empty => l.recDocUnreadable,
        }),
      ));
      return;
    }
    final thumb = added.isImage ? await widget.controller.documents.bytes(added.id) : null;
    if (!mounted) return;
    setState(() => _pending = ChatAttachment(documentId: added.id, name: name, thumbnail: thumb));
  }

  /// Opens the check-and-save screen with what femio already read from [turn]'s file.
  void _saveReading(AskTurn turn) => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => ScanDraftScreen(
          controller: widget.controller,
          documentId: turn.attachment!.documentId,
          today: _today(),
          initial: turn.reading,
        ),
      ));

  void _newChat() => setState(() {
        _turns.clear();
        _turnKeys.clear();
        _stage = _Stage.asking;
        _pending = null;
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
                onSaveReading: turn.attachment == null ? null : () => _saveReading(turn),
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

  /// Before her first question: what Ask femio does and two clear buttons (upload a report,
  /// log how she feels). No sample question: femio is a working product, not a demo (owner
  /// 2026-11-29).
  List<Widget> _emptyState(L10n l, TextTheme t) => [
        Text(l.askIntro, style: t.bodyMedium),
        const SizedBox(height: space5),
        FilledButton.tonalIcon(
          onPressed: _canAsk ? _attach : null,
          icon: const Icon(Icons.add_photo_alternate_outlined),
          label: Text(l.chatUploadButton),
        ),
        const SizedBox(height: space2),
        OutlinedButton.icon(
          onPressed: _canAsk ? () => showSayItSheet(context, controller: widget.controller, date: _today()) : null,
          icon: const Icon(Icons.edit_note_rounded),
          label: Text(l.chatLogButton),
        ),
      ];

  /// The Cloud boost step: exactly what will be sent, editable, with Send or read the sources.
  List<Widget> _confirm(L10n l, TextTheme t) => [
        const SizedBox(height: space4),
        NoticeCard(tone: NoticeTone.quiet, heading: l.askBoostHeading, body: l.askBoostConfirm),
        const SizedBox(height: space3),
        Text(l.askWillSend, style: t.titleSmall),
        const SizedBox(height: space2),
        TextField(
          controller: _outgoing,
          minLines: 1,
          maxLines: 4,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        const SizedBox(height: space2),
        PrivacyRow(text: l.askCloudPrivacy),
        const SizedBox(height: space3),
        FilledButton.icon(onPressed: _send, icon: const Icon(Icons.cloud_outlined), label: Text(l.askSend)),
        const SizedBox(height: space2),
        OutlinedButton(onPressed: _skipCloud, child: Text(l.askReadSourcesInstead)),
      ];
}
