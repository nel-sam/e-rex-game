import 'dart:math';

import 'furigana_text.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../core/progress.dart';
import '../l10n/app_localizations.dart';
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
    required this.onBack,
  });

  final Progress progress;
  final double height;
  final EdgeInsets insets;

  /// Saves [progress] after a setting changed.
  final VoidCallback onChanged;
  final VoidCallback onBack;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _credits = false;

  void _back() => _credits ? setState(() => _credits = false) : widget.onBack();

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
                    child: FuriganaText(
                      _credits ? l10n.credits : l10n.settings,
                      style: headingStyle(30),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: _credits
                    ? _Credits(bottom: widget.insets.bottom)
                    : _settings(l10n),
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
            onPressed: () => setState(() => _credits = true),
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

/// Who made what, and every licence the app ships with.
class _Credits extends StatelessWidget {
  const _Credits({required this.bottom});

  final double bottom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: Palette.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        border: Border.all(color: Palette.ink, width: 4),
      ),
      child: FutureBuilder(
        future: LicenseRegistry.licenses.toList(),
        builder: (context, snapshot) => ListView(
          padding: EdgeInsets.fromLTRB(20, 18, 20, bottom + 24),
          children: [
            FuriganaText(l10n.creditsFonts, style: bodyStyle(15)),
            const SizedBox(height: 8),
            FuriganaText(l10n.creditsEngine, style: bodyStyle(15)),
            const SizedBox(height: 20),
            FuriganaText(l10n.licenses, style: headingStyle(20)),
            for (final entry in snapshot.data ?? const <LicenseEntry>[]) ...[
              const SizedBox(height: 14),
              FuriganaText(entry.packages.join(', '), style: headingStyle(15)),
              for (final paragraph in entry.paragraphs)
                Padding(
                  padding: EdgeInsets.only(
                    top: 6,
                    left: paragraph.indent > 0 ? 12.0 * paragraph.indent : 0,
                  ),
                  child: FuriganaText(
                    paragraph.text,
                    style: bodyStyle(12).copyWith(height: 1.5),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
