// UI/UX audit 2026-11-29: Settings language row, bottom-bar semantics and the add sheet's
// full-width AI rows at a large text scale (synthetic fixture: checks the code, not real use).

import 'package:femio/app.dart';
import 'package:femio/data/profile.dart';
import 'package:femio/data/store.dart';
import 'package:femio/features/home/add_sheet.dart';
import 'package:femio/features/settings/settings_screen.dart';
import 'package:femio/l10n/app_localizations.dart';
import 'package:femio/l10n/language_names.dart';
import 'package:femio/main.dart' show configureFormatting;
import 'package:femio/theme/femio_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/app_fonts.dart';

const _today = '2026-11-26';

Profile _profile() => Profile(
      goal: Goal.ttc,
      locale: 'en',
      birthYear: 1994,
      periodStarts: const ['2026-11-05'],
      periodLength: 5,
      cycleLength: 28,
      settings: AppSettings.defaultsFor('en').copyWith(storageNoticeSeen: true, assistantIntroSeen: true),
    );

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(() async {
    await loadAppFonts();
    configureFormatting();
  });

  testWidgets('language row shows the current name and the sheet switches language', (tester) async {
    _phone(tester);
    final c = FemioController(MemoryStore(_profile()), initialLocale: 'en');
    await c.load();
    await tester.pumpWidget(MaterialApp(
      theme: FemioTheme.light(),
      locale: const Locale('en'),
      supportedLocales: const [Locale('en'), Locale('ar'), Locale('fr'), Locale('es')],
      localizationsDelegates: const [
        L10n.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: SettingsScreen(controller: c),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(RadioListTile<String>), findsNothing);
    await tester.tap(find.text(nativeLanguageNames['en']!));
    await tester.pumpAndSettle();
    for (final name in nativeLanguageNames.values) {
      expect(find.text(name), findsWidgets);
    }
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    await tester.tap(find.text(nativeLanguageNames['fr']!));
    await tester.pumpAndSettle();
    expect(c.profile!.locale, 'fr');
  });

  testWidgets('the + is a button; Today, Calendar, Log, Learn are tabs 1 to 4 of 4', (tester) async {
    _phone(tester);
    final handle = tester.ensureSemantics();
    final c = FemioController(MemoryStore(_profile()), initialLocale: 'en');
    await c.load();
    await tester.pumpWidget(FemioApp(controller: c, today: _today));
    await tester.pumpAndSettle();
    final l = lookupL10n(const Locale('en'));
    final add = tester.getSemantics(find.bySemanticsLabel(l.navAdd).last);
    expect(add.flagsCollection.isButton, isTrue);
    expect(add.getSemanticsData().label, isNot(contains('Tab')));
    expect(find.bySemanticsLabel('${l.navLog}, Tab 3 of 4'), findsOneWidget);
    expect(find.bySemanticsLabel('${l.navLearn}, Tab 4 of 4'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('of 5')), findsNothing);
    handle.dispose();
  });

  testWidgets('add sheet rows stack full width at 1.6x text with no overflow', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532); // 390x844 at 3x
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final c = FemioController(MemoryStore(_profile()), initialLocale: 'en');
    await c.load();
    await tester.pumpWidget(MaterialApp(
      theme: FemioTheme.light(),
      locale: const Locale('en'),
      supportedLocales: const [Locale('en')],
      localizationsDelegates: const [
        L10n.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.6)),
        child: child!,
      ),
      home: Scaffold(body: AddSheet(controller: c, today: _today)),
    ));
    await tester.pumpAndSettle();
    final l = lookupL10n(const Locale('en'));
    expect(tester.takeException(), isNull);
    final ask = tester.getRect(find.text(l.addAsk));
    final log = tester.getRect(find.text(l.addLogWithFemio));
    expect(log.top, greaterThan(ask.bottom), reason: 'stacked, not side by side');
    final sheetWidth = tester.getSize(find.byType(AddSheet)).width;
    expect(tester.getSize(find.ancestor(of: find.text(l.addAsk), matching: find.byType(InkWell)).first).width,
        greaterThan(sheetWidth * 0.8));
    expect(find.bySemanticsLabel(l.addAsk), findsOneWidget);
  });
}
