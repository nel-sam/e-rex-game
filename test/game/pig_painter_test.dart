import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:tonde_buibui/game/pig_painter.dart';

Future<Image> _load(String path) async {
  final codec = await instantiateImageCodec(File(path).readAsBytesSync());
  return (await codec.getNextFrame()).image;
}

Future<Uint8List> _pixels(Image image) async =>
    (await image.toByteData(format: ImageByteFormat.rawStraightRgba))!.buffer
        .asUint8List();

/// Share of pixels that differ clearly between the assembled pig and [full].
Future<double> _difference(PigPainter painter, Image full) async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder)..scale(3);
  painter.paint(canvas);
  final built = await recorder.endRecording().toImage(900, 720);
  final a = await _pixels(built), b = await _pixels(full);
  var different = 0;
  for (var i = 0; i < a.length; i += 4) {
    final alphaA = a[i + 3], alphaB = b[i + 3];
    for (var c = 0; c < 4; c++) {
      final va = c == 3 ? alphaA : a[i + c] * alphaA ~/ 255;
      final vb = c == 3 ? alphaB : b[i + c] * alphaB ~/ 255;
      if ((va - vb).abs() > 48) {
        different++;
        break;
      }
    }
  }
  return different / (900 * 720);
}

void main() {
  // The shipped parts, checked against the supplied full pictures. The normal
  // face is not shipped, so it sits with the full pictures.
  const parts = 'assets/images';
  const art = 'test/art';
  // The supplied full_front art shows the normal face for some looks and the
  // happy face for others.
  const faces = {
    'baby': 'front_normal',
    'fluffy': 'front_happy',
    'pilot': 'front_normal',
    'butterfly': 'front_normal',
    'origami': 'front_normal',
    'gold': 'front_happy',
  };
  for (final MapEntry(key: look, value: face) in faces.entries) {
    testWidgets('$look with wings at rest matches the full artwork', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final wing = await _load('$parts/${look}_wing.webp');
        for (final (view, body, full) in [
          (
            PigView.front,
            face == 'front_normal'
                ? '$art/${look}_$face.png'
                : '$parts/${look}_$face.webp',
            'full_front',
          ),
          (PigView.back, '$parts/${look}_back.webp', 'full_back'),
        ]) {
          final difference = await _difference(
            PigPainter(body: await _load(body), wing: wing, view: view),
            await _load('$art/${look}_$full.png'),
          );
          printOnFailure('$look ${view.name}: $difference');
          expect(difference, lessThan(0.001), reason: view.name);
        }
      });
    });
  }
}
