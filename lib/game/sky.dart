import 'dart:ui';

import 'package:flame/components.dart';

import 'flight_game.dart';

/// Colours of one sky, measured from the mockups.
class SkyTheme {
  const SkyTheme({
    required this.sky,
    required this.chartShadow,
    required this.backClouds,
    required this.frontClouds,
  });

  static const morning = SkyTheme(
    sky: Color(0xFFA9E0EC),
    chartShadow: Color(0xFF86CBDB),
    backClouds: Color(0xFFD3F1F6),
    frontClouds: Color(0xFFFFFFFF),
  );

  final Color sky;
  final Color chartShadow;
  final Color backClouds;
  final Color frontClouds;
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

/// Distant clouds, behind the chart.
class BackClouds extends Component with HasGameReference<FlightGame> {
  BackClouds() : super(priority: 0);

  late final _paint = _tint(game.sky.backClouds);

  @override
  void render(Canvas canvas) {
    const puff = Size(136, 62);
    final front = game.layout.frontCloudY;
    final art = game.content.images;
    _draw(
      canvas,
      art.fromCache('cloud_puff_1.webp'),
      Offset(-55, front - 262),
      puff,
      _paint,
    );
    _draw(
      canvas,
      art.fromCache('cloud_puff_2.webp'),
      Offset(308, front - 131),
      puff,
      _paint,
    );
    final top = front - 64;
    _draw(
      canvas,
      art.fromCache('cloud_bank_1.webp'),
      Offset(0, top - _bankCrest),
      _bankSize,
      _paint,
    );
    // Fill below the artwork on tall screens.
    canvas.drawRect(
      Rect.fromLTRB(0, top + 100, 390, game.layout.height),
      Paint()..color = game.sky.backClouds,
    );
  }
}

/// Nearest clouds. Drawn over the pig's feet when it rests on them.
class FrontClouds extends Component with HasGameReference<FlightGame> {
  FrontClouds() : super(priority: 40);

  late final _paint = _tint(game.sky.frontClouds);

  @override
  void render(Canvas canvas) {
    final top = game.layout.frontCloudY;
    _draw(
      canvas,
      game.content.images.fromCache('cloud_bank_2.webp'),
      Offset(0, top - _bankCrest),
      _bankSize,
      _paint,
    );
    canvas.drawRect(
      Rect.fromLTRB(0, top + 100, 390, game.layout.height + 1),
      Paint()..color = game.sky.frontClouds,
    );
  }
}
