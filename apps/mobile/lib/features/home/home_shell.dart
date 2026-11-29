// The app once she is set up: the bottom navigation and the three tabs.
//
// Why it exists: it owns which tab is open and which day the Log tab shows, so tapping a
// calendar day can jump straight to that day's log without the tabs knowing each other.

import 'dart:async' show unawaited;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;

import '../../app.dart';
import '../../domain/dates.dart';
import '../../domain/store_prompts.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/femio_theme.dart';
import '../../theme/type_sizes.dart';
import '../../data/library.dart';
import '../../data/trusted_registry.dart';
import '../assistant/assistant_scope.dart';
import '../assistant/assistant_pill.dart';
import '../calendar/calendar_screen.dart';
import '../learn/learn_screen.dart';
import '../log/log_screen.dart';
import '../today/today_screen.dart';
import 'add_sheet.dart';
import 'save_failed_card.dart';
import 'update_card.dart';

/// The app once she is set up: Today, Calendar, Log and Learn (spec §4), with the "+"
/// in the middle of the bar (R8.29): it is an action, not a tab, so it never stays selected.
///
/// [controller] must be loaded with a profile. [today] fixes the date in tests.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller, this.today});
  final FemioController controller;
  final String? today;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  final _library = Library();

  /// Learn is built the first time she opens it: its guides load from assets, and
  /// nothing should be parsed (or spin) behind the Today tab.
  bool _learnOpened = false;
  late String _logDate = widget.today ?? todayISO();

  /// What Google Play said about a newer femio at this app start (R12.3).
  UpdatePrompt _update = UpdatePrompt.none;

  @override
  void initState() {
    super.initState();
    _checkForUpdate();
    // Build 10: parse her language's guides, load the trusted sources and ask AICore once,
    // in the background after the first frame, so her first question starts with all three ready.
    WidgetsBinding.instance.addPostFrameCallback((_) => _warmUp());
  }

  void _warmUp() {
    if (!mounted) return;
    final lang = Localizations.localeOf(context).languageCode;
    unawaited(_library.articles(lang));
    unawaited(loadTrustedRegistry());
    unawaited(AssistantScope.gatewayOf(context).status());
  }

  /// Asks Play once per app start. A high-priority release opens Play's full-screen update
  /// at once; any other shows the quiet card.
  Future<void> _checkForUpdate() async {
    final store = widget.controller.playStore;
    final mode = await store.checkUpdate();
    if (!mounted || mode == UpdatePrompt.none) return;
    if (mode == UpdatePrompt.immediate && await store.startUpdate(mode)) return;
    if (mounted) setState(() => _update = UpdatePrompt.banner);
  }

  Future<void> _startUpdate() async {
    setState(() => _update = UpdatePrompt.none);
    await widget.controller.playStore.startUpdate(UpdatePrompt.banner);
  }

  void _openLog(String date) => setState(() {
    _logDate = date;
    _tab = 2;
  });

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final today = widget.today ?? todayISO();
    final saveFailed = widget.controller.saveFailed;
    final topCard = _update == UpdatePrompt.banner || saveFailed;
    return Scaffold(
      body: Column(
        children: [
          if (topCard)
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  if (saveFailed)
                    SaveFailedCard(onRetry: widget.controller.retrySave),
                  if (_update == UpdatePrompt.banner)
                    UpdateCard(
                      onUpdate: _startUpdate,
                      onDismiss: () =>
                          setState(() => _update = UpdatePrompt.none),
                    ),
                ],
              ),
            ),
          // The card already sits below the status bar, so the tabs must not pad for it again.
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: topCard,
              child: _tabs(today),
            ),
          ),
        ],
      ),
      // R14.43: Ask femio is one tap away on every tab, with the one AI mark (the sparkle).
      // Her master switch off hides it, like the assistant doors in the "+" sheet.
      floatingActionButton:
          !(widget.controller.profile?.settings.assistantOn ?? true)
          ? null
          : FloatingActionButton.extended(
              heroTag: 'askFemio',
              onPressed: () => openAssistantDoor(
                context,
                AssistantDoor.ask,
                controller: widget.controller,
                today: today,
                library: _library,
              ),
              icon: const Icon(Icons.auto_awesome_rounded),
              label: Text(l.addAsk),
            ),
      // R8.29: the "+" sits in the middle of the bar (slot [addSlot]); the tabs keep their
      // own indices around it. The assistant's doors live in its sheet (R8.3).
      bottomNavigationBar: _BarSemantics(
        selectedTab: _tab,
        onSelect: (slot) => _select(slot, today),
        // The visual bar below stays as is; its own "Tab 3 of 5" semantics are replaced.
        child: NavigationBar(
          selectedIndex: _tab < addSlot ? _tab : _tab + 1,
          onDestinationSelected: (i) => _select(i, today),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.wb_sunny_outlined),
              selectedIcon: const Icon(Icons.wb_sunny_rounded),
              label: l.navToday,
            ),
            NavigationDestination(
              icon: const Icon(Icons.calendar_month_outlined),
              selectedIcon: const Icon(Icons.calendar_month_rounded),
              label: l.navCalendar,
            ),
            NavigationDestination(icon: const _AddButton(), label: l.navAdd),
            NavigationDestination(
              icon: const Icon(Icons.edit_note_outlined),
              selectedIcon: const Icon(Icons.edit_note_rounded),
              label: l.navLog,
            ),
            NavigationDestination(
              icon: const Icon(Icons.menu_book_outlined),
              selectedIcon: const Icon(Icons.menu_book_rounded),
              label: l.navLearn,
            ),
          ],
        ),
      ),
    );
  }

  /// Handles a tap on bar slot [i]: the "+" opens the sheet, any other slot opens its tab.
  void _select(int i, String today) {
    if (i == addSlot) {
      showAddSheet(
        context,
        controller: widget.controller,
        today: today,
        library: _library,
        onOpenLog: () => _openLog(today),
        onOpenLearn: () => setState(() {
          _tab = 3;
          _learnOpened = true;
        }),
      );
      return;
    }
    final tab = i < addSlot ? i : i - 1;
    setState(() {
      _tab = tab;
      if (tab == 3) _learnOpened = true;
      if (tab == 2 && _logDate.compareTo(today) > 0) _logDate = today;
    });
  }

  /// The four tabs, kept alive behind the navigation bar.
  Widget _tabs(String today) => IndexedStack(
    index: _tab,
    children: [
      TodayScreen(
        controller: widget.controller,
        today: today,
        onLog: () => _openLog(today),
        library: _library,
      ),
      CalendarScreen(
        controller: widget.controller,
        today: today,
        onDay: _openLog,
        library: _library,
      ),
      LogScreen(
        controller: widget.controller,
        today: today,
        date: _logDate,
        onDateChanged: (d) => setState(() => _logDate = d),
      ),
      if (_learnOpened)
        LearnScreen(library: _library, controller: widget.controller)
      else
        const SizedBox.shrink(),
    ],
  );
}

/// The bar position of the "+" (R8.29). Tests drive the bar by position, so they skip it.
const addSlot = 2;

/// The raised plum circle the "+" is drawn as, so it reads as the one action in the bar.
class _AddButton extends StatelessWidget {
  const _AddButton();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    // UX-20: the bar lays out an icon-sized slot, so the circle overflows it instead of
    // growing it; the "Add" label then sits on the same line as the other labels.
    final slot = IconTheme.of(context).size ?? 24;
    return SizedBox.square(
      dimension: slot,
      child: OverflowBox(
        maxWidth: addButtonSize,
        maxHeight: addButtonSize,
        child: Container(
          width: addButtonSize,
          height: addButtonSize,
          decoration: BoxDecoration(
            color: p.primarySolid,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.add_rounded, color: p.onPrimarySolid),
        ),
      ),
    );
  }
}

/// Height of the Material 3 navigation bar, used to size the screen-reader overlay.
const _barHeight = 80.0;

/// Replaces the bar's screen-reader tree (R14 audit, 2026-11-29).
///
/// Why: [NavigationBar] announces every slot as "Tab n of 5", so the "+" (an action) read as
/// tab 3 and pushed Log and Learn to tabs 4 and 5. Here the visual bar is hidden from
/// TalkBack and an invisible overlay announces the four real destinations as tabs 1-4 of 4,
/// and the "+" as a plain button (so the group is not a TabBar, whose children must all be tabs). Taps still reach the visual bar; the overlay only describes.
class _BarSemantics extends StatelessWidget {
  const _BarSemantics({
    required this.selectedTab,
    required this.onSelect,
    required this.child,
  });
  final int selectedTab;
  final ValueChanged<int> onSelect;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final loc = MaterialLocalizations.of(context);
    final labels = [l.navToday, l.navCalendar, l.navAdd, l.navLog, l.navLearn];
    const tabCount = 4;
    return Stack(
      children: [
        ExcludeSemantics(child: child),
        Positioned.fill(
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              height: _barHeight,
              child: Semantics(
                container: true,
                explicitChildNodes: true,
                child: Row(
                  children: [
                    for (var slot = 0; slot < labels.length; slot++)
                      Expanded(
                        child: slot == addSlot
                            ? Semantics(
                                button: true,
                                label: labels[slot],
                                onTap: () => onSelect(slot),
                                child: const SizedBox.expand(),
                              )
                            : Semantics(
                                role: SemanticsRole.tab,
                                selected:
                                    (slot < addSlot ? slot : slot - 1) ==
                                    selectedTab,
                                label:
                                    '${labels[slot]}, ${loc.tabLabel(tabIndex: (slot < addSlot ? slot : slot - 1) + 1, tabCount: tabCount)}',
                                onTap: () => onSelect(slot),
                                child: const SizedBox.expand(),
                              ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
