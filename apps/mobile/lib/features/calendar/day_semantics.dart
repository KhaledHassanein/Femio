// The one spoken label of a calendar day.
//
// Why it exists: a screen reader used to read each cell as a bare digit. TalkBack should
// hear "November 29, 2026, today, fertile window" in one go, built from the same marks the
// cell paints (`domain/day_marks.dart`), so what is heard is what is seen. No new logic.

import '../../domain/day_marks.dart';
import '../../l10n/app_localizations.dart';

/// [dateText] (already formatted, with weekday) followed by every state that applies to
/// the day, in a fixed order: today, period (logged), spotting, ovulation, fertile window,
/// predicted or possible period, logged symptoms. [mark] is null for an empty day.
String daySemanticsLabel(L10n l, {required String dateText, required DayMark? mark, required bool isToday}) {
  final states = <String>[
    if (isToday) l.calendarDayStateToday,
    if (mark != null) ...[
      if (mark.bleed) l.calendarDayStatePeriod else if (mark.spotting) l.calendarDayStateSpotting,
      if (mark.ovulation) l.calendarDayStateOvulation,
      if (mark.fertile) l.calendarDayStateFertile,
      if (mark.possible) l.calendarDayStatePossible else if (mark.predicted) l.calendarDayStatePredicted,
      if (mark.logged) l.calendarDayStateLogged,
    ],
  ];
  return [dateText, ...states].join(l.listSeparator);
}
