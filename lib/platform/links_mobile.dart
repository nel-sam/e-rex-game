import 'links.dart';

/// iOS and Android need a package such as url_launcher to open pages. Until
/// one is vetted and added, links are hidden there.
Links createLinks() => _NoLinks();

class _NoLinks implements Links {
  @override
  bool get canOpen => false;

  @override
  void open(Uri url) {}
}
