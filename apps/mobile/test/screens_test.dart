import 'dart:io';

import 'package:femio/app.dart';
import 'package:femio/data/play_store.dart';
import 'package:femio/data/profile.dart';
import 'package:femio/data/store.dart';
import 'package:femio/domain/appointments.dart';
import 'package:femio/domain/contractions.dart';
import 'package:femio/domain/hijri.dart';
import 'package:femio/domain/movements.dart';
import 'package:femio/domain/store_prompts.dart';
import 'package:femio/domain/weight.dart';
import 'package:femio/features/assistant/assistant_pill.dart';
import 'package:femio/features/assistant/ask_screen.dart';
import 'package:femio/features/log/log_screen.dart';
import 'package:femio/features/pregnancy/this_week_card.dart';
import 'package:femio/features/today/today_screen.dart';
import 'package:femio/features/pregnancy/week_strip.dart';
import 'package:femio/l10n/app_localizations.dart';
import 'package:femio/features/lock/pin_field.dart';
import 'package:femio/features/onboarding/widgets.dart';
import 'package:femio/features/settings/leaving_phone_screen.dart';
import 'package:femio/main.dart' show configureFormatting;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Screens at a 390×844 phone, in English and Arabic, light and dark (CLAUDE.md: a
/// screenshot is the test). Writes PNGs to `test/screenshots/` with
/// `flutter test --update-goldens test/screens_test.dart`; they are reviewed by eye
/// and not committed (fonts render slightly differently per platform).
const today = '2026-10-08';

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      final bytes = File(f).readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  await load('Newsreader', ['assets/fonts/Newsreader.ttf']);
  await load('PlusJakartaSans', ['assets/fonts/PlusJakartaSans.ttf']);
  await load('IBMPlexSansArabic', [
    'assets/fonts/IBMPlexSansArabic-Regular.ttf',
    'assets/fonts/IBMPlexSansArabic-Medium.ttf',
    'assets/fonts/IBMPlexSansArabic-SemiBold.ttf',
    'assets/fonts/IBMPlexSansArabic-Bold.ttf',
  ]);
  final sdk = Platform.environment['FLUTTER_ROOT'] ?? '/root/sdk/flutter';
  await load('MaterialIcons', ['$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
}

Future<void> _pump(WidgetTester tester, FemioController c, Brightness b) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2;
  tester.platformDispatcher.platformBrightnessTestValue = b;
  await c.load();
  await tester.pumpWidget(FemioApp(controller: c, today: today));
  await tester.pumpAndSettle();
}

/// Captures only under `--update-goldens`. The PNGs are not committed, so a plain
/// `flutter test` would have nothing to compare against; it still walks every screen
/// and checks the saved record, which is the part that can regress silently.
Future<void> _shoot(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  if (!autoUpdateGoldenFiles) return;
  // Shadows render as solid outlines under flutter_test (debugDisableShadows); the
  // phone draws them soft. Turning them on per capture made the suite time out.
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('screenshots/$name.png'));
}

void main() {
  setUpAll(() async {
    configureFormatting();
    await _loadFonts();
  });

  for (final b in Brightness.values) {
    final mode = b.name;
    for (final lang in ['en', 'ar']) {
      testWidgets('onboarding walk-through ($lang, $mode)', (tester) async {
        final c = FemioController(MemoryStore(), initialLocale: lang);
        await _pump(tester, c, b);
        await _shoot(tester, '${lang}_${mode}_01_welcome');

        await tester.tap(find.byType(FilledButton));
        await _shoot(tester, '${lang}_${mode}_02_goal');

        await tester.tap(find.byType(OptionTile).at(1)); // Get pregnant
        await _shoot(tester, '${lang}_${mode}_03_birth_year');

        await tester.tap(find.byType(FilledButton));
        await tester.pumpAndSettle();
        await tester.tap(find.text('1')); // 1 October, a week before 'today'
        await _shoot(tester, '${lang}_${mode}_04_last_period');

        await tester.tap(find.byType(FilledButton));
        await _shoot(tester, '${lang}_${mode}_05_period_length');
        await tester.tap(find.byType(FilledButton));
        await _shoot(tester, '${lang}_${mode}_06_cycle_length');
        await tester.tap(find.byType(FilledButton));
        await _shoot(tester, '${lang}_${mode}_07_trying');
        await tester.tap(find.byType(OptionTile).at(2)); // 6 to 12 months
        // R14.6a: the assistant introduction closes onboarding; nothing is saved before it.
        await _shoot(tester, '${lang}_${mode}_07b_assistant_intro');
        expect(c.profile, isNull);
        await tester.tap(find.byType(FilledButton));
        await _shoot(tester, '${lang}_${mode}_08_today_ttc');
        expect(c.profile?.settings.assistantIntroSeen, isTrue);
        expect(c.profile?.goal, Goal.ttc);
        expect(c.profile?.periodStarts, ['2026-10-01']);
      });
    }

    testWidgets('today, each goal ($mode)', (tester) async {
      final profiles = {
        'period': const Profile(goal: Goal.period, locale: 'en', birthYear: 1995, periodStarts: ['2026-09-21'], periodLength: 5, cycleLength: 28),
        'pregnant': const Profile(goal: Goal.pregnant, locale: 'ar', birthYear: 1993, edd: '2027-02-10'),
        'menopause': const Profile(goal: Goal.menopause, locale: 'en', birthYear: 1972, periodStarts: ['2026-05-02']),
        'irregular': const Profile(goal: Goal.period, locale: 'ar', birthYear: 1998, periodStarts: ['2026-09-21'], irregular: true),
      };
      for (final e in profiles.entries) {
        final c = FemioController(MemoryStore(e.value));
        await _pump(tester, c, b);
        await _shoot(tester, '${e.value.locale}_${mode}_today_${e.key}');
      }
    });
  }

  for (final b in Brightness.values) {
    for (final lang in ['en', 'ar']) {
      testWidgets('calendar and log ($lang, ${b.name})', (tester) async {
        // Arabic turns the Hijri day under each date on, as a new Arabic record does.
        var p = Profile(
            goal: Goal.ttc,
            locale: lang,
            birthYear: 1994,
            periodStarts: const ['2026-09-10'],
            cycleLength: 28,
            settings: AppSettings.defaultsFor(lang));
        for (final d in ['2026-10-01', '2026-10-02', '2026-10-03', '2026-10-04']) {
          p = p.withDayLog(d, DayLog(flow: d == '2026-10-02' ? 'heavy' : 'medium', terms: d == '2026-10-01' ? const ['cramps', 'fatigue'] : const []));
        }
        p = p.withDayLog('2026-10-06', const DayLog(flow: 'spotting', terms: ['calm', 'headache']));
        p = p.withDayLog('2026-10-08', const DayLog(terms: ['happy', 'bloating', 'creamy']));
        final c = FemioController(MemoryStore(p));
        await _pump(tester, c, b);
        await tester.tap(find.byIcon(Icons.calendar_month_outlined));
        await _shoot(tester, '${lang}_${b.name}_09_calendar');
        // The Hijri day sits under the Gregorian one in Arabic, and the month line under the title.
        // (A Gregorian day can share the digits of a Hijri day, so only the Arabic side asserts the day.)
        if (lang == 'ar') expect(find.text(hijriDay('2026-10-08')), findsWidgets);
        expect(find.text(hijriMonthLine('2026-10-01', '2026-10-31', 'ar')), lang == 'ar' ? findsOneWidget : findsNothing);
        await tester.tap(find.byIcon(Icons.edit_note_outlined));
        await _shoot(tester, '${lang}_${b.name}_10_log');
        // Logging from the screen saves to the record. Acne is past the folded five, so the
        // list opens first (owner 2026-11-27: folded symptoms, every one still one tap away).
        final showAll = find.text(lang == 'en' ? 'Show all symptoms' : 'عرض كل الأعراض');
        expect(find.text(lang == 'en' ? 'Acne' : 'حبّ الشباب'), findsNothing);
        await tester.ensureVisible(showAll);
        await tester.pumpAndSettle();
        await tester.tap(showAll);
        await tester.pumpAndSettle();
        final acne = find.text(lang == 'en' ? 'Acne' : 'حبّ الشباب');
        await tester.ensureVisible(acne);
        await tester.pumpAndSettle();
        await tester.tap(acne);
        await tester.pumpAndSettle();
        expect(c.profile!.logs[today]!.terms, contains('acne'));
      });
    }
  }

  for (final b in Brightness.values) {
    for (final lang in ['en', 'ar']) {
      testWidgets('ttc tools on Today and Log ($lang, ${b.name})', (tester) async {
        var p = Profile(goal: Goal.ttc, locale: lang, birthYear: 1990, periodStarts: const ['2026-09-30'], cycleLength: 29, tryingFor: TryingFor.over12);
        final temps = {'2026-10-03': 36.42, '2026-10-04': 36.38, '2026-10-05': 36.45, '2026-10-06': 36.40, '2026-10-07': 36.47};
        for (final e in temps.entries) {
          p = p.withDayLog(e.key, DayLog(bbt: e.value, opk: e.key == '2026-10-07' ? 'high' : 'negative'));
        }
        final c = FemioController(MemoryStore(p));
        await _pump(tester, c, b);
        tester.view.physicalSize = const Size(780, 3000);
        await tester.pumpAndSettle();
        await _shoot(tester, '${lang}_${b.name}_11_today_ttc_tools');
        tester.view.physicalSize = const Size(780, 1688);
        await tester.tap(find.byIcon(Icons.edit_note_outlined));
        await tester.pumpAndSettle();
        await tester.drag(find.byType(ListView).last, const Offset(0, -2400));
        await _shoot(tester, '${lang}_${b.name}_12_log_ttc');
        // Typing a temperature saves it; a typo is refused rather than recorded.
        await tester.enterText(find.byType(TextField).first, '365');
        await tester.tap(find.byType(FilledButton).last);
        await tester.pumpAndSettle();
        expect(c.profile!.logs[today]?.bbt, isNull);
        await tester.enterText(find.byType(TextField).first, '36.52');
        await tester.tap(find.byType(FilledButton).last);
        await tester.pumpAndSettle();
        expect(c.profile!.logs[today]!.bbt, 36.52);
      });
    }
  }

  for (final b in Brightness.values) {
    for (final lang in ['en', 'ar']) {
      testWidgets('pregnancy tools ($lang, ${b.name})', (tester) async {
        // Real clock: the tools are opened from Today, as she would. Times are relative.
        final now = DateTime.now().toUtc();
        String ago(int minutes, [int seconds = 0]) =>
            now.subtract(Duration(minutes: minutes, seconds: seconds)).toIso8601String();
        final p = Profile(
          goal: Goal.pregnant,
          locale: lang,
          birthYear: 1993,
          edd: '2026-10-28', // 37 weeks: the contraction timer comes first
          contractions: [
            for (final (i, m) in [40, 31, 23, 16, 10].indexed) Contraction('c$i', ago(m), ago(m - 1, 10)),
          ],
          movements: [
            for (final (i, (h, mins)) in [(5, 18), (4, 22), (3, 20), (2, 20), (1, 34)].indexed)
              MovementSession('m$i', ago(h * 60), ago(h * 60 - mins), 10),
          ],
          weights: const [
            WeightEntry('w1', '2026-08-01', 63.0, 'kg'),
            WeightEntry('w2', '2026-08-29', 64.4, 'kg'),
            WeightEntry('w3', '2026-09-26', 65.9, 'kg'),
          ],
          appointments: const [
            Appointment(id: 'a1', type: 'Growth scan', clinician: 'Dr Mansour', datetime: '2026-10-12T09:30',
                prep: ['Is the baby head down?', 'When do I stop work?']),
            Appointment(id: 'a2', type: 'Glucose test', datetime: '2026-09-24T08:00', resultsDue: '2026-10-01'),
          ],
        );
        final c = FemioController(MemoryStore(p));
        await _pump(tester, c, b);
        tester.view.physicalSize = const Size(780, 2600);
        await tester.pumpAndSettle();
        await _shoot(tester, '${lang}_${b.name}_13_today_pregnant_tools');

        await tester.ensureVisible(find.byIcon(Icons.timer_outlined));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.timer_outlined));
        await tester.pumpAndSettle();
        tester.view.physicalSize = const Size(780, 1688);
        await _shoot(tester, '${lang}_${b.name}_14_contractions');
        // Start, then stop: one more contraction, finished. (The ticker runs while timing,
        // so this pumps frames rather than settling.)
        await tester.tap(find.byType(FilledButton).first);
        await tester.pump(const Duration(seconds: 1));
        expect(c.profile!.contractions.last.endedAt, isNull);
        await tester.tap(find.byType(FilledButton).first);
        await tester.pumpAndSettle();
        expect(c.profile!.contractions, hasLength(6));
        expect(c.profile!.contractions.last.endedAt, isNotNull);
        // pageBack() looks for the English "Back" tooltip; tap the button itself.
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.byIcon(Icons.touch_app_outlined));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.touch_app_outlined));
        await tester.pumpAndSettle();
        await _shoot(tester, '${lang}_${b.name}_15_movements');
        // A session: start, three movements, finish. Saved on every tap.
        await tester.tap(find.byIcon(Icons.play_arrow_rounded));
        await tester.pumpAndSettle();
        for (var i = 0; i < 3; i++) {
          await tester.tap(find.byType(FilledButton).first);
          await tester.pumpAndSettle();
        }
        await _shoot(tester, '${lang}_${b.name}_16_movements_session');
        expect(c.profile!.movements.last.movementCount, 3);
        await tester.tap(find.byType(OutlinedButton));
        await tester.pumpAndSettle();
        expect(c.profile!.movements.last.endedAt, isNotNull);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.byIcon(Icons.event_note_outlined));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.event_note_outlined));
        await tester.pumpAndSettle();
        await _shoot(tester, '${lang}_${b.name}_17_appointments');
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.byIcon(Icons.monitor_weight_outlined));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.monitor_weight_outlined));
        await tester.pumpAndSettle();
        // A typo is refused; a reading is saved as typed.
        await tester.enterText(find.byType(TextField), '665');
        await tester.tap(find.byType(FilledButton).last);
        await tester.pumpAndSettle();
        expect(c.profile!.weights, hasLength(3));
        await tester.enterText(find.byType(TextField), '66.4');
        await tester.tap(find.byType(FilledButton).last);
        await tester.pumpAndSettle();
        expect(c.profile!.weights.last.value, 66.4);
        await _shoot(tester, '${lang}_${b.name}_18_weight');
      });
    }
  }

  for (final b in Brightness.values) {
    for (final lang in ['en', 'ar']) {
      testWidgets('settings and lock ($lang, ${b.name})', (tester) async {
        final p = Profile(goal: Goal.ttc, locale: lang, birthYear: 1994, periodStarts: const ['2026-09-10'], cycleLength: 28);
        final c = FemioController(MemoryStore(p));
        await _pump(tester, c, b);
        // The one-time storage notice shows on Today until she dismisses it.
        await _shoot(tester, '${lang}_${b.name}_12_today_notice');
        await tester.tap(find.byIcon(Icons.settings_outlined));
        await tester.pumpAndSettle();
        await _shoot(tester, '${lang}_${b.name}_13_settings');
        // Build 9: Appearance (light / dark / phone) is near the top; below it Hijri, the
        // reminder switches and the lock. The list is lazy, so count what is on screen.
        expect(find.byType(SegmentedButton<String>), findsOneWidget);
        expect(find.byType(SwitchListTile), findsAtLeastNWidgets(1));
        // Setting a PIN locks the next launch; the lock screen opens the record again.
        // PBKDF2 yields to the event loop, which testWidgets' fake clock never advances,
        // so the key derivation runs under runAsync (real time).
        await tester.runAsync(() => c.setPin('2468'));
        c.locked = true;
        c.notifyListeners();
        // The PIN field's caret blinks forever, so pumpAndSettle would never return;
        // pump a fixed frame and capture without settling.
        await tester.pump(const Duration(milliseconds: 400));
        if (autoUpdateGoldenFiles) {
          await expectLater(find.byType(MaterialApp), matchesGoldenFile('screenshots/${lang}_${b.name}_14_lock.png'));
        }
        expect(find.byType(PinField), findsOneWidget);
        expect(await tester.runAsync(() => c.unlock('0000')), isFalse);
        expect(await tester.runAsync(() => c.unlock('2468')), isTrue);
      });
    }
  }

  for (final b in Brightness.values) {
    for (final lang in ['en', 'ar']) {
      testWidgets('what can leave this phone and the update card ($lang, ${b.name})', (tester) async {
        final p = Profile(goal: Goal.ttc, locale: lang, birthYear: 1994, periodStarts: const ['2026-09-10'], cycleLength: 28);
        final c = FemioController(MemoryStore(p), playStore: const _BannerPlay());
        await _pump(tester, c, b);
        await _shoot(tester, '${lang}_${b.name}_15_update_card');
        expect(find.byIcon(Icons.system_update_rounded), findsOneWidget);
        await tester.tap(find.byIcon(Icons.settings_outlined));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(find.byIcon(Icons.wifi_tethering_rounded), 200);
        // Settings grew (widget switch, CSV row): bring the row fully on screen before the tap.
        await tester.ensureVisible(find.byIcon(Icons.wifi_tethering_rounded));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.wifi_tethering_rounded));
        await tester.pumpAndSettle();
        expect(find.byType(LeavingPhoneScreen), findsOneWidget);
        await _shoot(tester, '${lang}_${b.name}_16_leaving_phone');
      });
    }
  }

  group('Pregnancy by week (R8.6, R8.7, R9.1)', () {
    Finder listOf(Type screen) => find.descendant(of: find.byType(screen), matching: find.byType(Scrollable)).first;

    for (final (lang, b) in [('en', Brightness.light), ('en', Brightness.dark), ('ar', Brightness.light), ('ar', Brightness.dark)]) {
      testWidgets('this week on Today, the weeks on Calendar, bleeding on Log ($lang, ${b.name})', (tester) async {
        // Due 2027-02-10, today 2026-10-08: 22w1d.
        final p = Profile(goal: Goal.pregnant, locale: lang, birthYear: 1993, edd: '2027-02-10');
        final c = FemioController(MemoryStore(p));
        await _pump(tester, c, b);
        final l = await L10n.delegate.load(Locale(lang));
        // The card's content is tested with a pre-loaded library (pregnancy_week_screens_test);
        // here: Today places it for week 22.
        await tester.scrollUntilVisible(find.byType(ThisWeekCard, skipOffstage: false), 200, scrollable: listOf(TodayScreen));
        final card = tester.widget<ThisWeekCard>(find.byType(ThisWeekCard, skipOffstage: false));
        expect((card.week, card.totalDays), (22, 155));

        await tester.tap(find.byIcon(Icons.calendar_month_outlined));
        await tester.pumpAndSettle();
        expect(find.byType(PregnancyWeekStrip), findsOneWidget);
        expect(find.bySemanticsLabel(l.pregWeekCurrentLabel(22)), findsOneWidget, reason: 'her week is marked');
        // R8.4: no estimates are drawn in pregnancy, so the hint does not mention them.
        expect(find.text(l.calendarHintNoEstimates, skipOffstage: false), findsOneWidget);
        expect(find.text(l.calendarHint, skipOffstage: false), findsNothing);
        await _shoot(tester, '${lang}_${b.name}_20_pregnancy_weeks');
        await tester.tap(find.byIcon(Icons.edit_note_outlined));
        await tester.pumpAndSettle();
        expect(find.text(l.sectionBleedingPregnant), findsOneWidget);
        expect(find.text(l.sectionPeriod), findsNothing);
        expect(find.text(l.sectionOvulationTest, skipOffstage: false), findsNothing, reason: 'folded under All log items');
        await _shoot(tester, '${lang}_${b.name}_22_log_pregnant');
        // R8.4: Say it offers a pregnancy example, not the period one.
        await tester.tap(find.text(l.sayItButton));
        await tester.pumpAndSettle();
        // R14.6: every door shows the assistant's first-use sheet once.
        if (find.text(l.assistIntroContinue).evaluate().isNotEmpty) {
          await tester.tap(find.text(l.assistIntroContinue));
          await tester.pumpAndSettle();
        }
        expect(find.text(l.sayItHintPregnant), findsOneWidget);
        expect(find.text(l.sayItHint), findsNothing);
        await _shoot(tester, '${lang}_${b.name}_23_say_it_pregnant');
        await tester.tapAt(const Offset(20, 20));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(find.text(l.logAllItems, skipOffstage: false), 300, scrollable: listOf(LogScreen));
        await tester.ensureVisible(find.text(l.logAllItems, skipOffstage: false));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l.logAllItems));
        await tester.pumpAndSettle();
        expect(find.text(l.sectionOvulationTest, skipOffstage: false), findsOneWidget, reason: 'still reachable (rule 2)');
      });
    }
  });

  // R8.3 doors, reached since R8.29 through the "+" in the navigation bar.
  group('Assistant front door (R8.3, R8.29)', () {
    for (final (lang, b) in [('en', Brightness.light), ('en', Brightness.dark), ('ar', Brightness.light), ('ar', Brightness.dark)]) {
      testWidgets('the +, the first-use sheet once, then Ask femio ($lang, ${b.name})', (tester) async {
        final p = Profile(goal: Goal.ttc, locale: lang, birthYear: 1994, periodStarts: const ['2026-09-10'], cycleLength: 28);
        final c = FemioController(MemoryStore(p));
        await _pump(tester, c, b);
        final l = lookupL10n(Locale(lang));
        Future<void> openAsk() async {
          await tester.tap(find.text(l.navAdd));
          await tester.pumpAndSettle();
          await tester.tap(find.text(l.addAsk).last);
          await tester.pumpAndSettle();
        }

        await tester.tap(find.byIcon(Icons.calendar_month_outlined));
        await tester.pumpAndSettle();
        expect(find.text(l.navAdd), findsOneWidget, reason: 'the + is on every main tab');
        await openAsk();
        expect(find.byType(AssistantIntroSheet), findsOneWidget);
        await _shoot(tester, '${lang}_${b.name}_17_assistant_intro');
        expect(c.profile!.settings.cloudBoost, isFalse, reason: 'the sheet offers Cloud boost; it never turns it on');
        await tester.tap(find.byType(FilledButton).last);
        await tester.pumpAndSettle();
        expect(c.profile!.settings.assistantIntroSeen, isTrue);
        expect(find.byType(AskScreen), findsOneWidget);
        tester.state<NavigatorState>(find.byType(Navigator).first).pop();
        await tester.pumpAndSettle();
        await openAsk();
        expect(find.byType(AssistantIntroSheet), findsNothing, reason: 'the first-use sheet shows once');
        expect(find.byType(AskScreen), findsOneWidget);
      });
    }

    testWidgets('her master switch off hides the assistant doors', (tester) async {
      final p = Profile(goal: Goal.ttc, locale: 'en', birthYear: 1994, periodStarts: const ['2026-09-10'], cycleLength: 28);
      final c = FemioController(MemoryStore(p.copyWith(settings: p.settings.copyWith(assistantOn: false))));
      await _pump(tester, c, Brightness.light);
      final l = lookupL10n(const Locale('en'));
      await tester.tap(find.text(l.navAdd));
      await tester.pumpAndSettle();
      expect(find.text(l.addAsk), findsNothing);
      expect(find.byIcon(Icons.auto_awesome_rounded), findsNothing);
    });
  });
}

/// Play reports a normal-priority update, so the quiet card shows.
class _BannerPlay extends NoPlayStore {
  const _BannerPlay();
  @override
  Future<UpdatePrompt> checkUpdate() async => UpdatePrompt.banner;
}
