/// Turns finger slides and arrow keys into a steering value from -1 to 1.
///
/// Every touch flaps, so a short tap must not steer. Sliding past a small dead
/// zone steers, harder the further the finger goes. The anchor follows a long
/// slide, so turning back responds quickly from anywhere on the screen.
class Steering {
  static const deadZone = 6.0;
  static const reach = 36.0;

  final _anchors = <int, double>{};
  final _offsets = <int, double>{};
  bool leftKey = false;
  bool rightKey = false;

  void down(int pointer, double x) {
    _anchors[pointer] = x;
    _offsets[pointer] = 0;
  }

  void move(int pointer, double x) {
    final anchor = _anchors[pointer];
    if (anchor == null) return;
    final offset = (x - anchor).clamp(-reach, reach);
    _anchors[pointer] = x - offset;
    _offsets[pointer] = offset;
  }

  void up(int pointer) {
    _anchors.remove(pointer);
    _offsets.remove(pointer);
  }

  void clear() {
    _anchors.clear();
    _offsets.clear();
    leftKey = rightKey = false;
  }

  double get value {
    if (leftKey != rightKey) return leftKey ? -1 : 1;
    var strongest = 0.0;
    for (final offset in _offsets.values) {
      if (offset.abs() > strongest.abs()) strongest = offset;
    }
    if (strongest.abs() <= deadZone) return 0;
    return strongest.sign * (strongest.abs() - deadZone) / (reach - deadZone);
  }
}
