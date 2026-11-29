// UI audit 2026-11-29: Log date picker and compact strip, Calendar today pill / swipe /
// spoken day labels, Learn filter chips, reading time and clear button. Synthetic fixtures.

import 'dart:io';

import 'package:femio/app.dart';
import 'package:femio/data/library.dart';
import 'package:femio/data/profile.dart';
import 'package:femio/data/store.dart';
import 'package:femio/domain/day_marks.dart';
import 'package:femio/domain/learn_topics.dart';
import 'package:femio/domain/reading_time.dart';
import 'package:femio/features/calendar/calendar_screen.dart';
import 'package:femio/features/calendar/day_semantics.dart';
import 'package:femio/features/learn/learn_screen.dart';
import 'package:femio/features/log/log_screen.dart';
import 'package:femio/features/log/widgets/log_chip.dart';
import 'package:femio/l10n/app_localizations.dart';
import 'package:femio/main.dart' show configureFormatting;
import 'package:femio/theme/femio_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/app_fonts.dart';

const _today = '2026-11-29';

Future<FemioController> _controller(String lang) async {
  final p = Profile(
    goal: Goal.ttc,
    locale: lang,
    birthYear: 1994,
    periodStarts: const ['2026-11-01'],
    periodLength: 5,
    cycleLength: 28,
    settings: AppSettings.defaultsFor(lang).copyWith(storageNoticeSeen: true, showHijri: false),
  );
  final c = FemioController(MemoryStore(p), initialLocale: lang);
  await c.load();
  return c;
}

Future<void> _pump(WidgetTester tester, Widget home,
    {String lang = 'en', double scale = 1, Brightness b = Brightness.light}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3; // 390 x 844
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: b == Brightness.dark ? FemioTheme.dark() : FemioTheme.light(),
    locale: Locale(lang),
    supportedLocales: const [Locale('en'), Locale('ar'), Locale('fr'), Locale('es')],
    localizationsDelegates: const [
      L10n.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    builder: (context, child) =>
        MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
    home: home,
  ));
  await tester.pumpAndSettle();
}

Future<String> _fromDisk(String path) => File(path).readAsString();

void main() {
  setUpAll(() async {
    await loadAppFonts();
    configureFormatting();
  });

  group('reading time', () {
    test('about 200 words a minute, rounded up, at least 1', () {
      expect(readingMinutes(''), 1);
      expect(readingMinutes('one two'), 1);
      expect(readingMinutes(List.filled(200, 'w').join(' ')), 1);
      expect(readingMinutes(List.filled(201, 'w').join(' ')), 2);
      expect(readingMinutes(List.filled(800, 'w').join(' ')), 4);
    });
  });

  group('learn topics', () {
    test('weekly guides are pregnancy; unknown slugs are in no topic', () {
      expect(learnTopicOf('pregnancy-week-12'), LearnTopic.pregnancy);
      expect(learnTopicOf('pcos-signs'), LearnTopic.conditions);
      expect(learnTopicOf('no-such-guide'), isNull);
    });
  });

  group('Learn screen', () {
    testWidgets('filter chips narrow the list; For you shows every guide', (tester) async {
      final lib = Library(load: _fromDisk);
      await tester.runAsync(() => lib.articles('en')); // real file IO needs real time
      await _pump(tester, LearnScreen(library: lib), scale: 1.6);
      final l = lookupL10n(const Locale('en'));
      expect(find.text(l.learnFilterForYou), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'no overflow at 1.6x');
      final all = await lib.articles('en');
      await tester.ensureVisible(find.byKey(const ValueKey('learn-filter-conditions')));
      await tester.tap(find.byKey(const ValueKey('learn-filter-conditions')));
      await tester.pumpAndSettle();
      final conditions = all.where((a) => learnTopicOf(a.slug) == LearnTopic.conditions).first;
      expect(find.text(conditions.title), findsOneWidget);
      expect(find.text(all.firstWhere((a) => learnTopicOf(a.slug) == LearnTopic.newborn).title), findsNothing);
      await tester.ensureVisible(find.byKey(const ValueKey('learn-filter-forYou')));
      await tester.tap(find.byKey(const ValueKey('learn-filter-forYou')));
      await tester.pumpAndSettle();
      expect(find.text(all.first.title), findsOneWidget);
    });

    testWidgets('cards show reading time and button semantics; x clears the search', (tester) async {
      final lib = Library(load: _fromDisk);
      final handle = tester.ensureSemantics();
      await tester.runAsync(() => lib.articles('en'));
      await _pump(tester, LearnScreen(library: lib));
      final l = lookupL10n(const Locale('en'));
      expect(find.textContaining('min read'), findsWidgets);
      expect(find.bySemanticsLabel(RegExp('min read')), findsWidgets);
      expect(find.byTooltip(l.learnSearchClear), findsNothing);
      await tester.enterText(find.byType(TextField), 'pcos');
      await tester.pumpAndSettle();
      expect(find.byTooltip(l.learnSearchClear), findsOneWidget);
      await tester.tap(find.byTooltip(l.learnSearchClear));
      await tester.pumpAndSettle();
      expect(find.byTooltip(l.learnSearchClear), findsNothing);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
      handle.dispose();
    });
  });

  group('Calendar', () {
    test('day label lists today and every painted state, in one string', () {
      final l = lookupL10n(const Locale('en'));
      final m = DayMark()
        ..fertile = true
        ..ovulation = true
        ..logged = true;
      expect(
        daySemanticsLabel(l, dateText: 'Sunday, November 29, 2026', mark: m, isToday: true),
        'Sunday, November 29, 2026, today, likely ovulation, fertile window, has logged symptoms',
      );
      expect(daySemanticsLabel(l, dateText: 'D', mark: null, isToday: false), 'D');
    });

    testWidgets('today pill appears away from this month and returns; swipe changes month', (tester) async {
      final c = await _controller('en');
      await _pump(tester, Scaffold(body: CalendarScreen(controller: c, today: _today, onDay: (_) {})));
      final l = lookupL10n(const Locale('en'));
      expect(find.byKey(const ValueKey('calendar-today')), findsNothing);
      expect(find.text('November 2026'), findsOneWidget);
      // LTR: a swipe to the left goes forward.
      await tester.fling(find.text('November 2026'), const Offset(-300, 0), 1500);
      await tester.pumpAndSettle();
      expect(find.text('December 2026'), findsOneWidget);
      expect(find.byKey(const ValueKey('calendar-today')), findsOneWidget);
      await tester.fling(find.text('December 2026'), const Offset(300, 0), 1500);
      await tester.pumpAndSettle();
      await tester.fling(find.text('November 2026'), const Offset(300, 0), 1500);
      await tester.pumpAndSettle();
      expect(find.text('October 2026'), findsOneWidget);
      await tester.tap(find.text(l.navToday));
      await tester.pumpAndSettle();
      expect(find.text('November 2026'), findsOneWidget);
    });

    testWidgets('RTL mirrors the swipe', (tester) async {
      final c = await _controller('ar');
      await _pump(tester, Scaffold(body: CalendarScreen(controller: c, today: _today, onDay: (_) {})), lang: 'ar');
      expect(find.byKey(const ValueKey('calendar-today')), findsNothing);
      await tester.fling(find.byType(GridView), const Offset(300, 0), 1500); // rightwards = forward in RTL
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('calendar-today')), findsOneWidget);
    });

    testWidgets('today cell is announced with its date and state; weekday letters are silent (dark)', (tester) async {
      final c = await _controller('en');
      final handle = tester.ensureSemantics();
      await _pump(tester, Scaffold(body: CalendarScreen(controller: c, today: _today, onDay: (_) {})),
          b: Brightness.dark);
      expect(find.bySemanticsLabel(RegExp(r'^Sunday, November 29, 2026, today')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'^[MTWFS]$')), findsNothing);
      handle.dispose();
    });
  });

  group('Log screen', () {
    testWidgets('date pill opens a calendar; strip and chips survive 1.6x; chips are 48dp', (tester) async {
      final c = await _controller('en');
      var date = _today;
      await _pump(
        tester,
        StatefulBuilder(
          builder: (context, set) => Scaffold(
            body: LogScreen(controller: c, today: _today, date: date, onDateChanged: (d) => set(() => date = d)),
          ),
        ),
        scale: 1.6,
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(LogChip).first).height, greaterThanOrEqualTo(48));
      await tester.tap(find.textContaining('Nov 29'));
      await tester.pumpAndSettle();
      expect(find.byType(CalendarDatePicker), findsOneWidget);
      await tester.tap(find.text('15'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(date, '2026-11-15');
    });

    testWidgets('side-by-side strip at 1x has no overflow', (tester) async {
      final c = await _controller('en');
      await _pump(tester, Scaffold(body: LogScreen(controller: c, today: _today, date: _today, onDateChanged: (_) {})));
      expect(tester.takeException(), isNull);
    });
  });
}
