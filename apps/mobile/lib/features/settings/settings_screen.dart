// Settings: language, Hijri dates, reminders, the widget switch, the app lock, backup, and deleting everything.
//
// Why it exists: the app promised "change this any time" with nowhere to do it
// (study report 04). Everything here is about her phone and her record; nothing
// here talks to a server, because there is none.

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/material.dart';

import '../../app.dart';
import '../onboarding/onboarding_flow.dart';
import '../assistant/ai_mode_chip.dart';
import '../assistant/assistant_settings_screen.dart';
import '../../data/app_lock.dart';
import '../../data/app_version.dart';
import '../../data/profile.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/femio_theme.dart';
import '../../theme/spacing.dart';
import '../lock/pin_field.dart';
import '../plus/billing_probe_tile.dart';
import 'backup_actions.dart';
import 'csv_actions.dart';
import 'delete_dialog.dart';
import 'leaving_phone_screen.dart';
import 'reminders_section.dart';
import '../../l10n/language_names.dart';

/// The language names, in their own language, so each reader finds hers.

/// The Settings screen, reached from the header gear.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});
  final FemioController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => _build(context),
  );

  Widget _build(BuildContext context) {
    final l = L10n.of(context);
    final p = context.palette;
    final t = Theme.of(context).textTheme;
    final profile = controller.profile;
    final settings = profile?.settings;
    final current = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: space2),
        children: [
          ListTile(
            leading: const Icon(Icons.auto_awesome_rounded),
            title: Text(l.assistantSettingsTitle),
            subtitle: Text(
              l.assistantSettingsSub,
              style: t.bodySmall?.copyWith(color: p.textMuted),
            ),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AssistantSettingsScreen(controller: controller),
              ),
            ),
          ),
          // Build 9: the AI mode, changeable in one tap.
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              space4,
              0,
              space4,
              space2,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: AiModeChip(controller: controller),
            ),
          ),
          // R14.10: change her stage or correct an answer; everything she logged stays.
          if (profile != null) ...[
            ListTile(
              leading: const Icon(Icons.tune_rounded),
              title: Text(l.settingsStageTitle),
              subtitle: Text(
                l.settingsStageSub,
                style: t.bodySmall?.copyWith(color: p.textMuted),
              ),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      OnboardingFlow(controller: controller, editing: true),
                ),
              ),
            ),
          ],
          if (settings != null) ...[
            _Section(title: l.settingsAppearance),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: space4,
                vertical: space2,
              ),
              child: SegmentedButton<String>(
                segments: [
                  ButtonSegment(
                    value: themeSystem,
                    icon: const Icon(Icons.brightness_auto_outlined),
                    label: Text(l.themeSystem),
                  ),
                  ButtonSegment(
                    value: themeLight,
                    icon: const Icon(Icons.light_mode_outlined),
                    label: Text(l.themeLight),
                  ),
                  ButtonSegment(
                    value: themeDark,
                    icon: const Icon(Icons.dark_mode_outlined),
                    label: Text(l.themeDark),
                  ),
                ],
                selected: {settings.theme},
                showSelectedIcon: false,
                onSelectionChanged: (v) =>
                    controller.setSettings(settings.copyWith(theme: v.first)),
              ),
            ),
          ],
          // One row that shows her language in its own script; the four choices open in a sheet.
          ListTile(
            leading: const Icon(Icons.language_rounded),
            title: Text(l.settingsLanguage),
            subtitle: Text(
              nativeLanguageNames[current] ?? current,
              textDirection: _nameDirection(current),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _pickLanguage(context, current, profile),
          ),
          if (settings != null) ...[
            _Section(title: l.settingsDates),
            SwitchListTile(
              value: settings.showHijri,
              title: Text(l.settingsHijri),
              subtitle: Text(l.settingsHijriNote),
              onChanged: (v) =>
                  controller.setSettings(settings.copyWith(showHijri: v)),
            ),
          ],
          if (profile != null)
            RemindersSection(controller: controller, profile: profile),
          _Section(title: l.settingsPrivacy),
          // The widget exists on Android only; it stays neutral until she turns this on (R9.11).
          if (settings != null &&
              defaultTargetPlatform == TargetPlatform.android)
            SwitchListTile(
              value: settings.widgetDetails,
              title: Text(l.settingsWidgetDetails),
              subtitle: Text(l.settingsWidgetDetailsNote),
              onChanged: (v) =>
                  controller.setSettings(settings.copyWith(widgetDetails: v)),
            ),
          SwitchListTile(
            value: controller.lockEnabled,
            title: Text(l.settingsLock),
            subtitle: Text(l.settingsLockNote),
            onChanged: (on) => on ? _setPin(context) : _removePin(context),
          ),
          if (controller.lockEnabled)
            ListTile(
              leading: const Icon(Icons.pin_outlined),
              title: Text(l.changePin),
              onTap: () => _changePin(context),
            ),
          // SEC-1: the PIN always protects the screen; without one it is her choice.
          if (defaultTargetPlatform == TargetPlatform.android)
            SwitchListTile(
              value: controller.lockEnabled || controller.screenHidden,
              title: Text(l.settingsHideScreen),
              subtitle: Text(
                controller.lockEnabled
                    ? l.settingsHideScreenLocked
                    : l.settingsHideScreenNote,
              ),
              onChanged: controller.lockEnabled
                  ? null
                  : controller.setScreenHidden,
            ),
          ListTile(
            leading: const Icon(Icons.wifi_tethering_rounded),
            title: Text(l.leaveTitle),
            subtitle: Text(
              l.leaveSettingsSub,
              style: t.bodySmall?.copyWith(color: p.textMuted),
            ),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => LeavingPhoneScreen(controller: controller),
              ),
            ),
          ),
          if (profile != null) ...[
            _Section(title: l.backupSection),
            ListTile(
              leading: const Icon(Icons.save_alt_rounded),
              title: Text(l.exportBackup),
              subtitle: Text(
                l.backupHonesty,
                style: t.bodySmall?.copyWith(color: p.textMuted),
              ),
              onTap: () => exportBackupFlow(context, controller),
            ),
            ListTile(
              leading: const Icon(Icons.restore_rounded),
              title: Text(l.importBackup),
              onTap: () => importBackupFlow(context, controller),
            ),
            ListTile(
              leading: const Icon(Icons.table_chart_outlined),
              title: Text(l.exportCsv),
              subtitle: Text(
                l.csvNotEncrypted,
                style: t.bodySmall?.copyWith(color: p.textMuted),
              ),
              onTap: () => exportCsvFlow(context, profile),
            ),
          ],
          _Section(title: l.aboutSection),
          // R6.9 spike: visible in debug and profile builds only; a release build renders nothing.
          const BillingProbeTile(),
          const _VersionLine(),
          ListTile(
            leading: const Icon(Icons.article_outlined),
            title: Text(l.settingsLicences),
            onTap: () =>
                showLicensePage(context: context, applicationName: 'femio'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: space4),
            child: Text(
              l.wellnessDisclaimer,
              style: t.bodySmall?.copyWith(color: p.textMuted),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(space4, space2, space4, space2),
            child: Text(
              l.privacyLine,
              style: t.bodySmall?.copyWith(color: p.textMuted),
            ),
          ),
          const SizedBox(height: space4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: space4),
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: p.dangerText),
              onPressed: () => confirmDeleteEverything(context, controller),
              icon: const Icon(Icons.delete_outline_rounded),
              label: Text(l.deleteEverything),
            ),
          ),
          const SizedBox(height: space8),
        ],
      ),
    );
  }

  /// Text direction of a language's own name, so "العربية" shows right-to-left whatever the app language is.
  static TextDirection _nameDirection(String code) =>
      code == 'ar' ? TextDirection.rtl : TextDirection.ltr;

  /// Opens the language sheet. Choosing one does what the old radio tiles did: switch the app
  /// language now and, when a profile exists, remember it in her record's settings.
  Future<void> _pickLanguage(
    BuildContext context,
    String current,
    Profile? profile,
  ) async {
    final l = L10n.of(context);
    final chosen = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(space5, 0, space5, space2),
                child: Semantics(
                  header: true,
                  child: Text(
                    l.settingsLanguage,
                    style: Theme.of(sheet).textTheme.titleLarge,
                  ),
                ),
              ),
              for (final code in supportedLanguages)
                ListTile(
                  selected: code == current,
                  title: Text(
                    nativeLanguageNames[code]!,
                    textDirection: _nameDirection(code),
                  ),
                  trailing: code == current
                      ? const Icon(Icons.check_rounded)
                      : null,
                  onTap: () => Navigator.of(sheet).pop(code),
                ),
            ],
          ),
        ),
      ),
    );
    if (chosen == null || chosen == current) return;
    controller.setLanguage(chosen);
    if (profile != null) controller.save(profile.copyWith(locale: chosen));
  }

  Future<String?> _askPin(
    BuildContext context,
    String title, {
    bool confirm = false,
  }) async {
    final l = L10n.of(context);
    String? first;
    String? error;
    return showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(first == null ? title : l.enterPinAgain),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: space2),
                  child: Text(
                    error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              PinField(
                key: ValueKey('$first$error'),
                label: l.enterPin,
                minLength: minPinLength,
                maxLength: maxPinLength,
                onSubmit: (pin) {
                  if (!confirm) return Navigator.of(context).pop(pin);
                  if (first == null) return setState(() => first = pin);
                  if (first == pin) return Navigator.of(context).pop(pin);
                  setState(() {
                    first = null;
                    error = l.pinMismatch;
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _setPin(BuildContext context) async {
    final l = L10n.of(context);
    final pin = await _askPin(context, l.setPin, confirm: true);
    if (pin != null) await controller.setPin(pin);
  }

  Future<void> _changePin(BuildContext context) async {
    final l = L10n.of(context);
    if (!await _checkCurrent(context)) return;
    if (!context.mounted) return;
    final pin = await _askPin(context, l.setPin, confirm: true);
    if (pin != null) await controller.setPin(pin);
  }

  Future<void> _removePin(BuildContext context) async {
    if (!await _checkCurrent(context)) return;
    await controller.removePin();
  }

  Future<bool> _checkCurrent(BuildContext context) async {
    final l = L10n.of(context);
    final current = await _askPin(context, l.enterCurrentPin);
    if (current == null) return false;
    final ok = await controller.verifyPin(current);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.wrongPin)));
    }
    return ok;
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(space4, space4, space4, space1),
    child: Text(
      title,
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(color: context.palette.textMuted),
    ),
  );
}

/// "Version 1.0.0 (9)" at the top of About; nothing when the version cannot be read.
class _VersionLine extends StatelessWidget {
  const _VersionLine();

  /// Asked once per app run: the installed version does not change while it runs.
  static final Future<String?> _version = readAppVersion();

  @override
  Widget build(BuildContext context) => FutureBuilder<String?>(
    future: _version,
    builder: (context, snap) {
      final v = snap.data;
      if (v == null || v.isEmpty) return const SizedBox.shrink();
      final l = L10n.of(context);
      // Latin digits and brackets: isolate them so Arabic text around them does not reorder them.
      return ListTile(
        leading: const Icon(Icons.info_outline_rounded),
        title: Text(l.settingsVersion('\u2066$v\u2069')),
      );
    },
  );
}
