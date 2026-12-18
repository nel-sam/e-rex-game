import 'furigana_text.dart';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';
import '../platform/links.dart';
import 'style.dart';
import 'widgets.dart';

/// Children may play, so the game asks before it opens any web page. Wraps
/// the screens; [LeaveGame.ask] shows the question on top of them.
class LeaveGame extends StatefulWidget {
  const LeaveGame({super.key, required this.links, required this.child});

  final Links links;
  final Widget child;

  /// Whether pages can be opened in this build. Hide links when not.
  static bool canOpen(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_LeaveGameScope>()
          ?.state
          .widget
          .links
          .canOpen ??
      false;

  /// Asks the player, then opens [url] if they agree.
  static void ask(BuildContext context, Uri url) => context
      .dependOnInheritedWidgetOfExactType<_LeaveGameScope>()
      ?.state
      ._ask(url);

  @override
  State<LeaveGame> createState() => _LeaveGameState();
}

class _LeaveGameState extends State<LeaveGame> {
  Uri? _asking;

  void _ask(Uri url) => setState(() => _asking = url);

  void _cancel() => setState(() => _asking = null);

  void _open() {
    final url = _asking;
    setState(() => _asking = null);
    if (url != null) widget.links.open(url);
  }

  @override
  Widget build(BuildContext context) {
    final url = _asking;
    return _LeaveGameScope(
      state: this,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // The screen below cannot be used while the question shows.
          ExcludeFocus(
            excluding: url != null,
            child: ExcludeSemantics(
              excluding: url != null,
              child: widget.child,
            ),
          ),
          if (url != null)
            _Question(url: url, onOpen: _open, onCancel: _cancel),
        ],
      ),
    );
  }
}

class _LeaveGameScope extends InheritedWidget {
  const _LeaveGameScope({required this.state, required super.child});

  final _LeaveGameState state;

  @override
  bool updateShouldNotify(_LeaveGameScope old) => false;
}

class _Question extends StatelessWidget {
  const _Question({
    required this.url,
    required this.onOpen,
    required this.onCancel,
  });

  final Uri url;
  final VoidCallback onOpen;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return KeyActions(
      actions: {LogicalKeyboardKey.escape: onCancel},
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onCancel,
        child: ColoredBox(
          color: const Color(0x991C1719),
          child: Center(
            child: GestureDetector(
              // Taps on the card do not close it.
              onTap: () {},
              child: Container(
                width: 330,
                padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
                decoration: BoxDecoration(
                  color: Palette.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Palette.ink, width: 4),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FuriganaText(
                      l10n.leaveTitle,
                      textAlign: TextAlign.center,
                      style: headingStyle(22),
                    ),
                    const SizedBox(height: 10),
                    FuriganaText(
                      l10n.leaveBody,
                      textAlign: TextAlign.center,
                      style: bodyStyle(16).copyWith(height: 1.5),
                    ),
                    FuriganaText(
                      url.host,
                      textAlign: TextAlign.center,
                      style: bodyStyle(16, color: Palette.greenText),
                    ),
                    const SizedBox(height: 20),
                    PillButton(label: l10n.leaveOpen, onPressed: onOpen),
                    const SizedBox(height: 14),
                    PillButton(
                      label: l10n.leaveCancel,
                      color: Palette.white,
                      onPressed: onCancel,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
