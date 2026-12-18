import 'progress_store.dart';

/// The moments the brief asks sounds for.
enum Sfx { flap, correct, wrong, bump, levelUp }

/// Plays sounds. No audio files exist yet, so the game ships with
/// [SilentPlayer]. When files arrive, add an audio package (vetted first) and
/// a player that plays `assets/audio/<name>.<ext>` for each [Sfx] and the music.
/// Browsers only allow sound after the first tap; a player for the web must
/// wait for it.
abstract interface class SoundPlayer {
  void play(Sfx sfx);
  void startMusic();
  void stopMusic();
}

class SilentPlayer implements SoundPlayer {
  const SilentPlayer();

  @override
  void play(Sfx sfx) {}

  @override
  void startMusic() {}

  @override
  void stopMusic() {}
}

/// Sounds and music, silenced by the mute switch in settings.
class Sound {
  Sound(this._store, [this._player = const SilentPlayer()]) {
    _store.addListener(_update);
  }

  final ProgressStore _store;
  final SoundPlayer _player;
  bool _musicWanted = false;
  bool _musicPlaying = false;

  bool get muted => _store.progress.muted;

  void play(Sfx sfx) {
    if (!muted) _player.play(sfx);
  }

  /// Music plays during flights, unless muted.
  set music(bool wanted) {
    _musicWanted = wanted;
    _update();
  }

  void _update() {
    final play = _musicWanted && !muted;
    if (play == _musicPlaying) return;
    _musicPlaying = play;
    play ? _player.startMusic() : _player.stopMusic();
  }
}
