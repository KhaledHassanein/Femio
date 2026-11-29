// Ask femio as a chat with a picture or file (owner 2026-11-28, ADR-090).
//
// They prove: a photo from her gallery waits in the box, is kept in My documents, and is read
// on the phone with Gemini Nano before the question is answered from trusted sources; what was
// read is listed with a way to check and save it; on a phone with no AI that can read pictures
// nothing is sent and she is told why; the box stays ready for a follow-up, and every question
// stays in the thread. Everything is synthetic. Screenshots at 390x844 (EN and AR, light and
// dark) go to testing-results/2026-11-28-r16-ask-chat/ under `--update-goldens` only.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:femio/app.dart';
import 'package:femio/data/assistant_channel.dart';
import 'package:femio/data/document_source.dart';
import 'package:femio/data/profile.dart';
import 'package:femio/data/store.dart';
import 'package:femio/domain/assistant/cloud_prompt.dart';
import 'package:femio/domain/assistant/private_prompt.dart';
import 'package:femio/domain/assistant/source_registry.dart';
import 'package:femio/domain/assistant/uses.dart';
import 'package:femio/features/assistant/ask_chat_widgets.dart';
import 'package:femio/features/assistant/ask_screen.dart';
import 'package:femio/features/assistant/assistant_scope.dart';
import 'package:femio/l10n/app_localizations.dart';
import 'package:femio/main.dart' show configureFormatting;
import 'package:femio/theme/femio_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/app_fonts.dart';

const _out = '../../../testing-results/2026-11-28-r16-ask-chat';
const _today = '2026-11-28';

final _png = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==');

final _registry = SourceRegistry.fromJson(
  jsonDecode(File('assets/trusted_sources/registry.json').readAsStringSync()) as Map<String, Object?>,
);

const _labReply = '''
DATE|2026-11-02
LAB|TSH|3.1|mIU/L|0.4-4.0
LAB|Free T4|1.2|ng/dL|0.8-1.8
MED|Folic acid|5 mg|once a day
''';

const _answer = 'Folic acid before pregnancy helps prevent some birth defects [1].';

/// A phone whose AI the test sets: it reads pages into [_labReply] and answers with [_answer].
class _Bridge implements AssistantBridge {
  _Bridge({this.nano = true});
  final bool nano;
  final prompts = <PrivatePrompt>[];
  final cloud = <CloudPrompt>[];

  @override
  Future<AssistantStatus> status() async =>
      AssistantStatus(configured: nano, onDevice: nano ? OnDeviceModel.available : OnDeviceModel.unavailable);

  @override
  Future<bool> downloadModel() async => true;

  @override
  Future<String?> runPrivate(PrivatePrompt prompt) async {
    prompts.add(prompt);
    return prompt.use == AssistantUse.scanDocument ? _labReply : _answer;
  }

  @override
  Future<HybridReply?> runHybrid(CloudPrompt prompt) async {
    cloud.add(prompt);
    return null;
  }

  @override
  Future<bool> openSource(String url) async => true;
}

/// Her photo library holds one picture.
class _Device implements DocumentSource {
  @override
  Future<List<PickedDocument>> pickFiles() async => [?await pickFile()];

  @override
  Future<List<PickedDocument>> pickFromGalleryMany() async => [?await pickFromGallery()];

  @override
  Future<PickedDocument?> pickFile() async => null;

  @override
  Future<PickedDocument?> takePhoto() async => null;

  @override
  Future<PickedDocument?> pickFromGallery() async => PickedDocument(_png, 'lab-results.png', mime: 'image/png');

  @override
  Future<List<Uint8List>> pdfPages(Uint8List pdf) async => const [];

  @override
  Future<bool> share(Uint8List bytes, String name, String mime) async => true;
}

Profile _profile(String lang) => Profile(
      goal: Goal.ttc,
      locale: lang,
      birthYear: 1994,
      periodStarts: const ['2026-11-05'],
      cycleLength: 28,
      settings: AppSettings.defaultsFor(lang).copyWith(storageNoticeSeen: true, showHijri: false, assistantIntroSeen: true),
    );

Future<FemioController> _controller(String lang) async {
  final c = FemioController(MemoryStore(_profile(lang)), initialLocale: lang, deviceFiles: _Device());
  await c.load();
  return c;
}

Future<void> _pump(WidgetTester tester, String lang, Brightness b, AssistantBridge bridge, FemioController c) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: b == Brightness.dark ? FemioTheme.dark() : FemioTheme.light(),
    locale: Locale(lang),
    supportedLocales: const [Locale('en'), Locale('ar'), Locale('fr'), Locale('es')],
    localizationsDelegates: const [
      L10n.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    builder: (context, child) => AssistantScope(bridge: bridge, child: child!),
    home: AskScreen(controller: c, registry: _registry, today: _today),
  ));
  await tester.pumpAndSettle();
}

/// Adds the gallery photo through the paperclip.
Future<void> _attachPhoto(WidgetTester tester, L10n l) async {
  await tester.tap(find.byTooltip(l.attachReport));
  await tester.pumpAndSettle();
  await tester.tap(find.text(l.chatAttachGallery));
  await tester.pumpAndSettle();
}

/// The box at the bottom (an answer's save card has fields of its own).
final _box = find.descendant(of: find.byType(ChatComposer), matching: find.byType(TextField));

Future<void> _send(WidgetTester tester, String text) async {
  await tester.enterText(_box, text);
  await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await loadAppFonts();
    configureFormatting();
  });

  testWidgets('a gallery photo is read on the phone, listed, and the question answered from sources', (tester) async {
    final l = lookupL10n(const Locale('en'));
    final bridge = _Bridge();
    final c = await _controller('en');
    await _pump(tester, 'en', Brightness.light, bridge, c);
    await _attachPhoto(tester, l);
    expect(find.text(l.chatAttachKept), findsOneWidget, reason: 'the waiting file says where it is kept');
    expect(c.documents.all, hasLength(1), reason: 'kept in My documents on the phone');
    await _send(tester, 'What is folic acid for?');
    expect(bridge.prompts.map((p) => p.use), containsAllInOrder([AssistantUse.scanDocument, AssistantUse.askOnPhone]));
    expect(bridge.cloud, isEmpty, reason: 'Nano is on the phone; nothing leaves');
    expect(find.text(l.chatReadTitle(3)), findsOneWidget);
    expect(find.text(l.chatReadSave), findsOneWidget);
    expect(find.textContaining('Folic acid before pregnancy'), findsOneWidget);
    expect(c.profile!.record, isEmpty, reason: 'nothing is saved until she checks it');
    final field = tester.widget<TextField>(_box);
    expect(field.enabled, isTrue, reason: 'the box stays ready for a follow-up');
    expect(field.decoration?.hintText, l.chatFollowUpHint);
  });

  testWidgets('a file alone is asked about with "What does this say?"', (tester) async {
    final l = lookupL10n(const Locale('en'));
    final c = await _controller('en');
    await _pump(tester, 'en', Brightness.light, _Bridge(), c);
    await _attachPhoto(tester, l);
    await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
    await tester.pumpAndSettle();
    expect(find.text(l.chatAboutAttachment, skipOffstage: false), findsOneWidget);
    expect(find.text(l.chatReadTitle(3), skipOffstage: false), findsOneWidget);
  });

  testWidgets('with no AI that can read pictures, nothing is sent and she is told why', (tester) async {
    final l = lookupL10n(const Locale('en'));
    final bridge = _Bridge(nano: false);
    final c = await _controller('en');
    await _pump(tester, 'en', Brightness.light, bridge, c);
    await _attachPhoto(tester, l);
    await _send(tester, 'What does this say?');
    expect(bridge.prompts, isEmpty);
    expect(bridge.cloud, isEmpty);
    expect(find.text(l.chatAttachNoAi, skipOffstage: false), findsOneWidget);
    expect(find.byType(ChatReadCard), findsNothing);
  });

  testWidgets('every question stays in the thread, and New chat clears it', (tester) async {
    final l = lookupL10n(const Locale('en'));
    final c = await _controller('en');
    await _pump(tester, 'en', Brightness.light, _Bridge(), c);
    await _send(tester, 'What helps with period cramps?');
    await _send(tester, 'Is folic acid needed before pregnancy?');
    expect(find.text('Is folic acid needed before pregnancy?'), findsOneWidget, reason: 'the newest question is in view');
    await tester.scrollUntilVisible(find.text('What helps with period cramps?'), -300, scrollable: find.byType(Scrollable).first);
    expect(find.text('What helps with period cramps?'), findsOneWidget, reason: 'the first question is still in the thread');
    await tester.tap(find.byTooltip(l.chatNew));
    await tester.pumpAndSettle();
    expect(find.byType(ChatQuestionBubble, skipOffstage: false), findsNothing);
    expect(find.text(l.askStartersTitle), findsOneWidget, reason: 'back to the empty chat with its starters');
  });

  for (final (lang, b) in [
    ('en', Brightness.light),
    ('en', Brightness.dark),
    ('ar', Brightness.light),
    ('ar', Brightness.dark),
  ]) {
    testWidgets('shots: empty chat and a photo answer ($lang ${b.name})', (tester) async {
      final l = lookupL10n(Locale(lang));
      final c = await _controller(lang);
      await _pump(tester, lang, b, _Bridge(), c);
      await expectLater(find.byType(AskScreen), matchesGoldenFile('$_out/${lang}_${b.name}_empty.png'));
      await _attachPhoto(tester, l);
      await _send(tester, lang == 'ar' ? 'ما فائدة حمض الفوليك؟' : 'What is folic acid for?');
      await expectLater(find.byType(AskScreen), matchesGoldenFile('$_out/${lang}_${b.name}_photo_answer.png'));
    });
  }
}
