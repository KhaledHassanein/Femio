// Today's "Your health, in one place" grid: her health record, charts, medicines and the visit
// summary, each one tap away (owner 2026-11-29: Today works as a home screen).
//
// Why it exists: the health record lived seven sections deep in the "+" sheet (UI/UX audit
// 2026-11-29). Each tile says what is there, or, when empty, what the part is for and when it
// fills (a chart needs two readings), so a blank record teaches instead of looking broken.

import 'package:flutter/material.dart';

import '../../app.dart';
import '../../data/library.dart';
import '../../domain/home_overview.dart';
import '../../domain/record_charts.dart' show chartMinReadings;
import '../../l10n/app_localizations.dart';
import '../../theme/femio_theme.dart';
import '../../theme/radii.dart';
import '../../theme/spacing.dart';
import '../../theme/type_sizes.dart';
import '../assistant/assistant_pill.dart' show AssistantDoor, openAssistantDoor;
import '../record/charts_screen.dart' show openCharts;
import '../record/medicines_screen.dart';
import '../record/record_screen.dart';

/// The grid for [controller]'s record on [today] (ISO day). [library] is passed to the visit
/// summary door.
class HomeOverviewGrid extends StatelessWidget {
  const HomeOverviewGrid({super.key, required this.controller, required this.today, this.library});
  final FemioController controller;
  final String today;
  final Library? library;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final t = Theme.of(context).textTheme;
    final o = homeOverview(controller.profile!);
    void push(Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
    final tiles = [
      _HomeTile(
        icon: Icons.folder_shared_outlined,
        title: l.recTitle,
        line: o.recordItems == 0 ? l.homeRecordEmpty : l.homeRecordCount(o.recordItems),
        empty: o.recordItems == 0,
        onTap: () => push(RecordScreen(controller: controller, today: today)),
      ),
      _HomeTile(
        icon: Icons.show_chart_rounded,
        title: l.chartTitle,
        line: o.charts == 0 ? l.homeChartsEmpty(chartMinReadings) : l.homeChartsCount(o.charts),
        empty: o.charts == 0,
        onTap: () => openCharts(context, controller, today),
      ),
      _HomeTile(
        icon: Icons.medication_outlined,
        title: l.medTitle,
        line: o.medicines == 0 ? l.homeMedsEmpty : l.homeMedsCount(o.medicines),
        empty: o.medicines == 0,
        onTap: () => push(MedicinesScreen(controller: controller, today: today)),
      ),
      _HomeTile(
        icon: Icons.assignment_outlined,
        title: l.visitButton,
        line: l.homeVisitHint(o.visits),
        empty: false,
        onTap: () => openAssistantDoor(context, AssistantDoor.visit, controller: controller, today: today, library: library),
      ),
    ];
    return Semantics(
      container: true,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(header: true, child: Text(l.homeSectionTitle, style: t.titleMedium)),
        const SizedBox(height: space3),
        // Two columns that keep equal heights per row and grow with large text.
        for (var i = 0; i < tiles.length; i += 2) ...[
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: tiles[i]),
              const SizedBox(width: space3),
              Expanded(child: i + 1 < tiles.length ? tiles[i + 1] : const SizedBox.shrink()),
            ]),
          ),
          const SizedBox(height: space3),
        ],
      ]),
    );
  }
}

/// One tile: icon, title and one line. [empty] tints the line as guidance rather than a count.
class _HomeTile extends StatelessWidget {
  const _HomeTile({required this.icon, required this.title, required this.line, required this.empty, required this.onTap});
  final IconData icon;
  final String title;
  final String line;
  final bool empty;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      child: Material(
        color: p.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusMd), side: BorderSide(color: p.border)),
        child: InkWell(
          borderRadius: BorderRadius.circular(radiusMd),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: minTapTarget),
            child: Padding(
              padding: const EdgeInsets.all(space3),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(icon, size: iconSizeTile, color: p.primary),
                const SizedBox(height: space2),
                Text(title, style: t.titleSmall),
                const SizedBox(height: space1),
                Text(line, style: t.bodySmall?.copyWith(color: empty ? p.textMuted : p.text)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
