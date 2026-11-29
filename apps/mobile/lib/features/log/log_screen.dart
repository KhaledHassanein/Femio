// The Log tab: one day's flow, mood, symptoms, discharge, ovulation test, temperature, note.
//
// Why it exists: logging must take seconds, so every tap saves at once (no save button
// to forget). The chip and the temperature field are widgets under widgets/; this file
// is only the layout and the wiring from a tap to the saved day.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../app.dart';
import '../../data/profile.dart';
import '../../domain/dates.dart';
import '../../domain/log_vocabulary.g.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/log_labels.g.dart';
import '../../theme/femio_theme.dart';
import '../../theme/spacing.dart';
import '../../theme/radii.dart';
import '../../theme/type_sizes.dart';
import '../../widgets/tab_header.dart';
import '../../domain/prediction_explain.dart';
import '../../domain/assistant/safety.dart';
import '../assistant/safety_notice.dart';
import '../assistant/assistant_pill.dart' show AssistantDoor, openAssistantDoor;
import '../calendar/prediction_sheets.dart';
import '../help/red_flags_screen.dart';
import 'widgets/log_chip.dart';
import 'widgets/log_door_strip.dart';
import 'widgets/note_field.dart';
import 'widgets/symptoms_section.dart';
import 'widgets/temperature_field.dart';

/// The earliest year the date picker offers (a log older than this is not a real use case).
const int logEarliestYear = 2015;

/// One day's log. Every tap saves (no save button to forget); the vocabulary is the
/// website's, generated (`scripts/mobile/sync-log-vocabulary.mjs`), and every term is
/// available whatever her goal (rule 2).
///
/// [date] is the ISO day being edited and [today] the latest day she may open (no
/// logging the future); [onDateChanged] receives the day when she steps back or forward.
class LogScreen extends StatelessWidget {
  const LogScreen({
    super.key,
    required this.controller,
    required this.today,
    required this.date,
    required this.onDateChanged,
  });
  final FemioController controller;
  final String today;
  final String date;
  final ValueChanged<String> onDateChanged;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final p = context.palette;
    final t = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final profile = controller.profile!;
        final log =
            profile.logs[date] ?? (profile.periodStarts.contains(date) ? const DayLog(flow: 'medium') : const DayLog());

        void save(DayLog next) => controller.setDayLog(date, next);
        // R10.13 / U17: when a logged period moves the next-period estimate, say so, as
        // ranges, with a way to ask why.
        Future<void> setFlow(String? flow) async {
          final before = profile;
          await controller.setDayLog(date, log.copyWith(flow: flow));
          final after = controller.profile;
          if (after == null || !context.mounted) return;
          String range(String a, String b) =>
              l.rangeValue(DateFormat.MMMd(locale).format(fromISO(a)), DateFormat.MMMd(locale).format(fromISO(b)));
          final text = predictionChangeText(l, predictionChange(before, after), range);
          if (text == null) return;
          ScaffoldMessenger.maybeOf(context)
            ?..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(text),
                action: SnackBarAction(
                  label: l.predictionWhy,
                  onPressed: () => showWhyRangeSheet(context, profile: after, range: range),
                ),
              ),
            );
        }

        void toggle(String key) {
          final terms = [...log.terms];
          terms.contains(key) ? terms.remove(key) : terms.add(key);
          save(log.copyWith(terms: terms));
        }

        Widget section(String title, List<Widget> chips) => Padding(
          padding: const EdgeInsets.only(top: space5h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(header: true, child: Text(title, style: t.titleMedium)),
              const SizedBox(height: space2h),
              Wrap(spacing: space2, runSpacing: space2, children: chips),
            ],
          ),
        );

        Widget termChips(LogDimension d, Color tint, Color ink) => Wrap(
          spacing: space2,
          runSpacing: space2,
          children: [
            for (final term in logTerms.where((x) => x.dimension == d))
              LogChip(
                label: logLabel(l, term.key),
                selected: log.terms.contains(term.key),
                // Elevated terms stay quiet on a shared screen (vocabulary.ts).
                tint: term.elevated ? p.surfaceSunken : tint,
                ink: term.elevated ? p.text : ink,
                onTap: () => toggle(term.key),
              ),
          ],
        );

        // R8.7: in pregnancy, bleeding is a warning sign, not a period, and the ovulation test
        // and temperature fold under "All log items" (still reachable, rule 2).
        final pregnant = profile.goal == Goal.pregnant && profile.birthDate == null;
        final fertilityItems = [
          section(l.sectionOvulationTest, [
            for (final r in opkResults)
              LogChip(
                label: opkLabel(l, r),
                selected: log.opk == r,
                tint: p.successSoft,
                ink: p.successText,
                onTap: () => save(log.copyWith(opk: log.opk == r ? null : r)),
              ),
          ]),
          section(l.sectionTemperature, [
            TemperatureField(
              key: ValueKey('bbt-$date'),
              initial: log.bbt,
              hint: l.temperatureHint,
              saveLabel: l.temperatureSave,
              clearLabel: l.temperatureClear,
              invalid: l.invalidBbt,
              onSave: (v) => save(log.copyWith(bbt: v)),
            ),
          ]),
        ];

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(space5, space4, space5, fabClearance),
            children: [
              TabHeader(title: l.logTitle, controller: controller),
              const SizedBox(height: space3),
              Container(
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(radiusPill),
                  border: Border.all(color: p.border),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => onDateChanged(addDays(date, -1)),
                      icon: const Icon(Icons.chevron_left_rounded),
                      tooltip: l.previousDay,
                    ),
                    Expanded(
                      // Tapping the date opens a calendar to jump to any past day.
                      child: Semantics(
                        button: true,
                        hint: l.logPickDateHelp,
                        // Its own transparent Material, so the ripple never depends on the parent.
                        child: Material(
                          type: MaterialType.transparency,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(radiusPill),
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: fromISO(date),
                                firstDate: DateTime.utc(logEarliestYear),
                                lastDate: fromISO(today),
                                helpText: l.logPickDateHelp,
                                initialEntryMode: DatePickerEntryMode.calendarOnly,
                              );
                              if (picked != null) onDateChanged(toISO(picked));
                            },
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: minTapTarget),
                              child: Center(
                                child: Text(
                                  date == today
                                      ? '${l.navToday} · ${DateFormat.MMMd(locale).format(fromISO(date))}'
                                      : DateFormat.MMMMEEEEd(locale).format(fromISO(date)),
                                  textAlign: TextAlign.center,
                                  style: t.titleMedium,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: date.compareTo(today) >= 0 ? null : () => onDateChanged(addDays(date, 1)),
                      icon: const Icon(Icons.chevron_right_rounded),
                      tooltip: l.nextDay,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: space3),
              // ADR-078: one sentence instead of forty taps, read on the phone; and a report, scan
              // or PDF from the page where she logs (owner 2026-11-28). One compact strip.
              LogDoorStrip(
                firstLabel: l.sayItButton,
                firstIcon: Icons.auto_awesome_rounded,
                onFirst: () => openAssistantDoor(context, AssistantDoor.sayIt, controller: controller, today: date),
                secondLabel: l.attachReportButton,
                secondIcon: Icons.attach_file_rounded,
                onSecond: () =>
                    openAssistantDoor(context, AssistantDoor.scanReport, controller: controller, today: today),
              ),
              section(
                pregnant ? l.sectionBleedingPregnant : (profile.isPostpartum ? l.ppBleedingSection : l.sectionPeriod),
                [
                  LogChip(
                    label: l.flowNone,
                    selected: log.flow == null,
                    tint: p.surfaceSunken,
                    ink: p.text,
                    onTap: () => setFlow(null),
                  ),
                  for (final f in flowLevels)
                    LogChip(
                      label: flowLabel(l, f),
                      selected: log.flow == f,
                      tint: p.logPeriodAlt,
                      ink: p.logPeriod,
                      icon: Icons.water_drop_rounded,
                      onTap: () => setFlow(f),
                    ),
                ],
              ),
              // R8.20, MR-61: any bleeding after a year without periods needs a doctor.
              if (profile.goal == Goal.menopause) ...[
                const SizedBox(height: space2),
                Text(l.menoBleedLogNote, style: t.bodySmall),
              ],
              // R8.19, MR-60: after birth the bleed is healing, not a period.
              if (profile.isPostpartum) ...[const SizedBox(height: space2), Text(l.ppBleedingNote, style: t.bodySmall)],
              if (pregnant) ...[
                const SizedBox(height: space2),
                Text(l.bleedingPregnantNote, style: t.bodySmall),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    onPressed: () =>
                        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const RedFlagsScreen())),
                    child: Text(l.pregRedFlagsMore),
                  ),
                ),
              ],
              section(l.sectionMood, [termChips(LogDimension.mood, p.logMoodAlt, p.warningText)]),
              // Owner 2026-11-27: folded to a few, with "Other" in her words and "Show all".
              section(l.sectionSymptoms, [
                SymptomsSection(
                  key: ValueKey('symptoms-$date'),
                  logs: profile.logs,
                  day: log,
                  onToggle: toggle,
                  onOther: (v) => save(
                    controller.profile!.logs[date]?.copyWith(otherSymptoms: v) ?? log.copyWith(otherSymptoms: v),
                  ),
                  below: switch (log.otherSymptoms) {
                    final words? => switch (safetySignalFor(words, profile, today)) {
                      final signal when signal != SafetySignal.none && signal != SafetySignal.birthControl => Padding(
                        padding: const EdgeInsets.only(top: space3),
                        child: SafetyNotice(signal: signal),
                      ),
                      _ => null,
                    },
                    null => null,
                  },
                ),
              ]),
              section(l.sectionDischarge, [termChips(LogDimension.discharge, p.logDischargeAlt, p.logDischarge)]),
              if (!pregnant) ...fertilityItems,
              section(l.sectionMore, [termChips(LogDimension.intercourse, p.surfaceSunken, p.text)]),
              if (pregnant)
                Padding(
                  padding: const EdgeInsets.only(top: space4),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: EdgeInsets.zero,
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    title: Text(l.logAllItems, style: t.titleMedium),
                    subtitle: Text(l.logAllItemsSub, style: t.bodySmall),
                    children: fertilityItems,
                  ),
                ),
              section(l.logNoteSection, [
                NoteField(
                  key: ValueKey('note-$date'),
                  initial: log.note,
                  hint: l.logNoteHint,
                  reassurance: l.logNoteSaved,
                  onSave: (v) => save(log.copyWith(note: v)),
                ),
                // CLIN-12: the note runs the same rules as Say it (ADR-078 §4). Birth-control
                // questions are for Ask; a diary line such as "took my pill" is not one.
                if (log.note case final note?)
                  if (safetySignalFor(note, profile, today) case final signal
                      when signal != SafetySignal.none && signal != SafetySignal.birthControl) ...[
                    const SizedBox(height: space3),
                    SafetyNotice(signal: signal),
                  ],
              ]),
              const SizedBox(height: space6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_outline_rounded, size: iconSizeInline, color: p.textSubtle),
                  const SizedBox(width: space1h),
                  Flexible(child: Text(l.logSavedNote, style: t.bodySmall)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
