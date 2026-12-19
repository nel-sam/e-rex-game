import 'dart:math';

import 'furigana_text.dart';
import 'leave_game.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../core/progress.dart';
import '../l10n/app_localizations.dart';
import '../platform/links.dart';
import 'style.dart';
import 'widgets.dart';

/// Settings: sound, language, furigana and credits. There is no mockup, so it follows
/// the outfit and guide screens.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.progress,
    required this.height,
    required this.insets,
    required this.onChanged,
    required this.onOrigin,
    required this.onBack,
    this.showCredits = false,
  });

  final Progress progress;
  final double height;
  final EdgeInsets insets;

  /// Saves [progress] after a setting changed.
  final VoidCallback onChanged;

  /// Opens the page about the drawing ブイちゃん comes from.
  final VoidCallback onOrigin;
  final VoidCallback onBack;

  /// Open on the credits, as when coming back from the origin page.
  final bool showCredits;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

enum _View { settings, credits, licenses }

class _SettingsScreenState extends State<SettingsScreen> {
  late var _view = widget.showCredits ? _View.credits : _View.settings;

  void _back() => switch (_view) {
    _View.settings => widget.onBack(),
    _View.credits => setState(() => _view = _View.settings),
    _View.licenses => setState(() => _view = _View.credits),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final top = max(widget.insets.top + 8, widget.height < 760 ? 16.0 : 47.0);
    return KeyActions(
      actions: {LogicalKeyboardKey.escape: _back},
      child: ColoredBox(
        color: Palette.stageSkies[0],
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, top, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  BackButton(label: l10n.back, onPressed: _back),
                  const SizedBox(width: 15),
                  Expanded(
                    child: FuriganaText(switch (_view) {
                      _View.settings => l10n.settings,
                      _View.credits => l10n.credits,
                      _View.licenses => l10n.licenses,
                    }, style: headingStyle(30)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: switch (_view) {
                  _View.settings => _settings(l10n),
                  _View.credits => _Credits(
                    bottom: widget.insets.bottom,
                    onOrigin: widget.onOrigin,
                    onLicenses: () => setState(() => _view = _View.licenses),
                  ),
                  _View.licenses => _Licenses(bottom: widget.insets.bottom),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _settings(AppLocalizations l10n) {
    final progress = widget.progress;
    final language = Localizations.localeOf(context).languageCode;
    void change(VoidCallback update) {
      setState(update);
      widget.onChanged();
    }

    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: widget.insets.bottom + 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Card(
            title: l10n.sound,
            note: l10n.soundSoon,
            child: _Choice(
              options: [l10n.on, l10n.off],
              selected: progress.muted ? 1 : 0,
              onSelected: (i) => change(() => progress.muted = i == 1),
            ),
          ),
          const SizedBox(height: 16),
          _Card(
            title: l10n.language,
            child: _Choice(
              options: [l10n.languageJa, l10n.languageEn],
              selected: language == 'en' ? 1 : 0,
              onSelected: (i) =>
                  change(() => progress.language = Progress.languages[i]),
            ),
          ),
          // Readings are for Japanese text only.
          if (language == 'ja') ...[
            const SizedBox(height: 16),
            _Card(
              title: l10n.furiganaSetting,
              child: _Choice(
                options: [l10n.on, l10n.off],
                selected: progress.furigana ? 0 : 1,
                onSelected: (i) => change(() => progress.furigana = i == 0),
              ),
            ),
          ],
          const SizedBox(height: 24),
          PillButton(
            label: l10n.credits,
            color: Palette.white,
            height: 54,
            fontSize: 19,
            onPressed: () => setState(() => _view = _View.credits),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child, this.note});

  final String title;
  final String? note;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final note = this.note;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
      decoration: BoxDecoration(
        color: Palette.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Palette.ink, width: 4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FuriganaText(title, style: headingStyle(20)),
          const SizedBox(height: 10),
          child,
          if (note != null) ...[
            const SizedBox(height: 6),
            FuriganaText(note, style: bodyStyle(14, color: Palette.mutedInk)),
          ],
        ],
      ),
    );
  }
}

/// Two or more options side by side; the chosen one is green.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<String> options;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 0; i < options.length; i++) ...[
        if (i > 0) const SizedBox(width: 12),
        Expanded(
          child: Pressable(
            label: options[i],
            toggled: i == selected,
            onPressed: () => onSelected(i),
            builder: (pressed) => Container(
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: i == selected
                    ? Palette.green
                    : pressed
                    ? Palette.offWhite
                    : Palette.white,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: Palette.ink, width: 3.5),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: FuriganaText(options[i], style: headingStyle(18)),
                ),
              ),
            ),
          ),
        ),
      ],
    ],
  );
}

/// Who made what, kept short. The licences are one step further in.
class _Credits extends StatelessWidget {
  const _Credits({
    required this.bottom,
    required this.onOrigin,
    required this.onLicenses,
  });

  final double bottom;
  final VoidCallback onOrigin;
  final VoidCallback onLicenses;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _Sheet(
      child: ListView(
        padding: EdgeInsets.fromLTRB(20, 18, 20, bottom + 24),
        children: [
          FuriganaText(l10n.originCredit, style: bodyStyle(15)),
          const SizedBox(height: 10),
          PillButton(
            label: l10n.originLink,
            color: Palette.paleGreen,
            height: 50,
            fontSize: 17,
            onPressed: onOrigin,
          ),
          const SizedBox(height: 18),
          FuriganaText(l10n.creditsFonts, style: bodyStyle(15)),
          const SizedBox(height: 8),
          FuriganaText(l10n.creditsEngine, style: bodyStyle(15)),
          if (LeaveGame.canOpen(context)) ...[
            const SizedBox(height: 18),
            PillButton(
              label: l10n.erexSite,
              color: Palette.white,
              height: 50,
              fontSize: 17,
              onPressed: () => LeaveGame.ask(context, Links.erexSite),
            ),
          ],
          const SizedBox(height: 26),
          if (LeaveGame.canOpen(context))
            Center(
              child: _SmallLink(
                l10n.privacyPolicy,
                () => LeaveGame.ask(context, Links.privacyPolicy),
              ),
            ),
          Center(child: _SmallLink(l10n.licenses, onLicenses)),
        ],
      ),
    );
  }
}

/// Every licence the app ships with, as the open source licences require,
/// by package. Tap a package to read its licence.
class _Licenses extends StatefulWidget {
  const _Licenses({required this.bottom});

  final double bottom;

  @override
  State<_Licenses> createState() => _LicensesState();
}

class _LicensesState extends State<_Licenses> {
  late final Future<Map<String, List<LicenseEntry>>> _byPackage = () async {
    final byPackage = <String, List<LicenseEntry>>{};
    await for (final entry in LicenseRegistry.licenses) {
      for (final package in entry.packages) {
        (byPackage[package] ??= []).add(entry);
      }
    }
    return Map.fromEntries(
      byPackage.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }();

  String? _open;

  @override
  Widget build(BuildContext context) => _Sheet(
    child: FutureBuilder(
      future: _byPackage,
      builder: (context, snapshot) {
        final packages = snapshot.data ?? const {};
        return ListView(
          padding: EdgeInsets.fromLTRB(14, 10, 14, widget.bottom + 24),
          children: [
            for (final MapEntry(key: package, value: entries)
                in packages.entries) ...[
              Pressable(
                label: package,
                toggled: _open == package,
                onPressed: () =>
                    setState(() => _open = _open == package ? null : package),
                builder: (pressed) => Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${_open == package ? '▾' : '▸'} $package',
                    style: bodyStyle(
                      15,
                      color: pressed ? Palette.mutedInk : Palette.ink,
                    ),
                  ),
                ),
              ),
              if (_open == package)
                for (final entry in entries)
                  for (final paragraph in entry.paragraphs)
                    Padding(
                      padding: EdgeInsets.only(
                        top: 6,
                        left: 6 + 12.0 * max(0, paragraph.indent),
                        right: 6,
                      ),
                      child: Text(
                        paragraph.text,
                        style: bodyStyle(12).copyWith(height: 1.5),
                      ),
                    ),
            ],
          ],
        );
      },
    ),
  );
}

/// The white sheet the credits and licences sit on.
class _Sheet extends StatelessWidget {
  const _Sheet({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Palette.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      border: Border.all(color: Palette.ink, width: 4),
    ),
    child: child,
  );
}

/// Small underlined text that works as a button, 48 high to be easy to tap.
class _SmallLink extends StatelessWidget {
  const _SmallLink(this.text, this.onPressed);

  final String text;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Pressable(
    label: text,
    onPressed: onPressed,
    builder: (pressed) => Container(
      constraints: const BoxConstraints(minHeight: 48, minWidth: 96),
      alignment: Alignment.center,
      child: FuriganaText(
        text,
        style: bodyStyle(
          14,
          color: pressed ? Palette.ink : Palette.mutedInk,
        ).copyWith(decoration: TextDecoration.underline),
      ),
    ),
  );
}
