import 'links_mobile.dart'
    if (dart.library.js_interop) 'links_web.dart'
    as platform;

/// Opens web pages outside the game. The game asks the player first (see
/// lib/ui/leave_game.dart).
abstract interface class Links {
  factory Links() => platform.createLinks();

  /// E-REX's website, the game's only external link.
  static final erexSite = Uri.parse('https://e-rex.jp/');

  /// False where this build cannot open pages yet. Links are then hidden.
  bool get canOpen;

  void open(Uri url);
}
