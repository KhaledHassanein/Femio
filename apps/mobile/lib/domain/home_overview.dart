// What Today's "Your health, in one place" grid says about each part of her record (owner
// 2026-11-29: Today works as a home screen, and an empty part says what it is and when it fills).
//
// Why it exists: the grid shows counts and "ready" states, and screens never calculate
// (CLAUDE.md pillar 2). This file counts from her record only; it adds no medical meaning.

import '../data/profile.dart';
import 'health_record.dart';
import 'record_charts.dart';

/// Counts for the home grid. A zero means the tile shows its "what this is" guidance.
class HomeOverview {
  const HomeOverview({
    required this.recordItems,
    required this.charts,
    required this.medicines,
    required this.visits,
  });

  /// Entries in her health record plus the documents she kept.
  final int recordItems;

  /// Charts she can open: record series with [chartMinReadings] readings, plus weight.
  final int charts;

  /// Medicines in her record.
  final int medicines;

  /// Visits in her record.
  final int visits;
}

/// Counts [profile]'s record for the home grid. Pure and total.
HomeOverview homeOverview(Profile profile) {
  final record = profile.record;
  final weightChart = profile.weights.length >= chartMinReadings ? 1 : 0;
  return HomeOverview(
    recordItems: record.length + profile.attachments.length,
    charts: buildChartSeries(record).length + weightChart,
    medicines: record.where((e) => e.kind == RecordKind.medicine).length,
    visits: record.where((e) => e.kind == RecordKind.visit).length,
  );
}
