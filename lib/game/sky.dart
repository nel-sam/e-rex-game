import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import 'flight_game.dart';

enum SkyArt { none, sun, moon, planet }

/// Colours and scenery of one sky, measured from the mockups.
class SkyTheme {
  const SkyTheme({
    required this.sky,
    required this.chartShadow,
    required this.backClouds,
    required this.frontClouds,
    this.puffs = true,
    this.stars,
    this.art = SkyArt.none,
    this.dark = false,
  });

  /// Mockup 04.
  static const morning = SkyTheme(
    sky: Color(0xFFA9E0EC),
    chartShadow: Color(0xFF86CBDB),
    backClouds: Color(0xFFD3F1F6),
    frontClouds: Color(0xFFFFFFFF),
  );

  /// Mockups 06 and 13.
  static const sunset = SkyTheme(
    sky: Color(0xFFFFB59A),
    chartShadow: Color(0xFFE99880),
    backClouds: Color(0xFFFFD0BD),
    frontClouds: Color(0xFFFFEAE2),
    art: SkyArt.sun,
  );

  /// Mockups 09 and 14.
  static const night = SkyTheme(
    sky: Color(0xFF39447F),
    chartShadow: Color(0xFF2B3366),
    backClouds: Color(0xFF5661A2),
    frontClouds: Color(0xFF7D89C2),
    puffs: false,
    stars: 'stars_night.webp',
    art: SkyArt.moon,
    dark: true,
  );

  /// Mockups 10 and 16. No clouds in space.
  static const space = SkyTheme(
    sky: Color(0xFF1B1B33),
    chartShadow: Color(0xFF11111F),
    backClouds: null,
    frontClouds: null,
    puffs: false,
    stars: 'stars_space.webp',
    art: SkyArt.planet,
    dark: true,
  );

  static SkyTheme forStage(int stage) =>
      const [morning, sunset, night, space][stage - 1];

  final Color sky;
  final Color chartShadow;

  /// Null where the sky has no clouds.
  final Color? backClouds;
  final Color? frontClouds;
  final bool puffs;

  /// The star field drawn over the whole sky, if any.
  final String? stars;
  final SkyArt art;

  /// Light text and ropes are needed on this sky.
  final bool dark;

  /// Paints the stars and the sun, moon or planet behind everything else.
  /// [floor] is the top of the front clouds.
  void paintScenery(
    Canvas canvas, {
    required double height,
    required double floor,
    required Image? Function(String name) image,
  }) {
    final stars = this.stars == null ? null : image(this.stars!);
    if (stars != null) {
      // Drawn for a 390 x 844 screen. Taller screens stretch it.
      canvas.drawImageRect(
        stars,
        Offset.zero & Size(stars.width.toDouble(), stars.height.toDouble()),
        Rect.fromLTWH(0, 0, 390, max(844.0, height)),
        Paint()..filterQuality = FilterQuality.medium,
      );
    }
    switch (art) {
      case SkyArt.none:
        break;
      case SkyArt.sun:
        _drawImage(canvas, image('sun.webp'), Offset(320, floor - 170), 128);
      case SkyArt.moon:
        _drawImage(canvas, image('moon.webp'), Offset(330, floor - 172), 70);
      case SkyArt.planet:
        _drawImage(canvas, image('planet.webp'), Offset(338, floor - 128), 98);
    }
  }

  void _drawImage(Canvas canvas, Image? image, Offset center, double width) {
    if (image == null) return;
    final height = width * image.height / image.width;
    canvas.drawImageRect(
      image,
      Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
      Rect.fromCenter(center: center, width: width, height: height),
      Paint()..filterQuality = FilterQuality.medium,
    );
  }
}

Paint _tint(Color color) => Paint()
  ..filterQuality = FilterQuality.medium
  ..colorFilter = ColorFilter.mode(color, BlendMode.srcIn);

void _draw(Canvas canvas, Image image, Offset at, Size size, Paint paint) {
  canvas.drawImageRect(
    image,
    Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
    at & size,
    paint,
  );
}

const _bankSize = Size(390, 160);

/// Highest point of the cloud bank artwork, from its top edge.
const _bankCrest = 26.0;

/// Scenery and distant clouds, behind the chart.
class BackClouds extends Component with HasGameReference<FlightGame> {
  BackClouds() : super(priority: 0);

  @override
  void render(Canvas canvas) {
    final sky = game.sky;
    final front = game.layout.frontCloudY;
    final art = game.content.images;
    sky.paintScenery(
      canvas,
      height: game.layout.height,
      floor: front,
      image: (name) => art.containsKey(name) ? art.fromCache(name) : null,
    );
    final color = sky.backClouds;
    if (color == null) return;
    final paint = _tint(color);
    if (sky.puffs) {
      const puff = Size(136, 62);
      _draw(
        canvas,
        art.fromCache('cloud_puff_1.webp'),
        Offset(-55, front - 262),
        puff,
        paint,
      );
      _draw(
        canvas,
        art.fromCache('cloud_puff_2.webp'),
        Offset(308, front - 131),
        puff,
        paint,
      );
    }
    final top = front - 64;
    _draw(
      canvas,
      art.fromCache('cloud_bank_1.webp'),
      Offset(0, top - _bankCrest),
      _bankSize,
      paint,
    );
    // Fill below the artwork on tall screens.
    canvas.drawRect(
      Rect.fromLTRB(0, top + 100, 390, game.layout.height),
      Paint()..color = color,
    );
  }
}

/// Nearest clouds. Drawn over the pig's feet when it rests on them.
class FrontClouds extends Component with HasGameReference<FlightGame> {
  FrontClouds() : super(priority: 40);

  @override
  void render(Canvas canvas) {
    final color = game.sky.frontClouds;
    if (color == null) return;
    final top = game.layout.frontCloudY;
    _draw(
      canvas,
      game.content.images.fromCache('cloud_bank_2.webp'),
      Offset(0, top - _bankCrest),
      _bankSize,
      _tint(color),
    );
    canvas.drawRect(
      Rect.fromLTRB(0, top + 100, 390, game.layout.height + 1),
      Paint()..color = color,
    );
  }
}
