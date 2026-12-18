import 'package:flutter_test/flutter_test.dart';
import 'package:tonde_buibui/core/progress.dart';
import 'package:tonde_buibui/platform/progress_store.dart';
import 'package:tonde_buibui/platform/sound.dart';

import '../fixtures.dart';

void main() {
  test('plays sounds and music until muted', () {
    final store = ProgressStore.memory();
    final player = RecordingPlayer();
    final sound = Sound(store, player)
      ..play(Sfx.flap)
      ..music = true;
    expect(player.heard, [Sfx.flap, 'music on']);

    store.progress.muted = true;
    store.save();
    sound.play(Sfx.correct);
    expect(player.heard, [Sfx.flap, 'music on', 'music off']);

    store.progress.muted = false;
    store.save();
    expect(player.heard.last, 'music on', reason: 'music comes back');
    sound.music = false;
    expect(player.heard.last, 'music off');
  });

  test('a muted game starts silent', () {
    final player = RecordingPlayer();
    Sound(ProgressStore.memory(Progress(muted: true)), player)
      ..music = true
      ..play(Sfx.levelUp);
    expect(player.heard, isEmpty);
  });
}
