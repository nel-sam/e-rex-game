# とんで！ブイブイ (Tonde! BuiBui)

A small learning game for E-REX. Players fly a winged pig, ブイちゃん, into the
right part of a cloud shaped like a butcher's chart. Built with Flutter and
Flame for iOS, Android and the web, including as a LINE Mini App.

Status: **milestone 6, release preparation.** All four stages, levels, outfits, the master screen,
settings (sound, Japanese or English, furigana, credits), the origin page,
the obstacles page, screen-reader labels and the supplied phase 2 artwork.
Store steps are in [RELEASE.md](RELEASE.md).
Choices the briefs left open are in
[DECISIONS.md](DECISIONS.md).

## Set up

Needs Flutter (version in `.flutter-version`), Node 22 and Python 3.

```sh
flutter pub get
python3 -m venv .venv && .venv/bin/pip install -r tools/requirements.txt
```

## Run and test

```sh
flutter run -d chrome        # or an Android or iOS device
flutter analyze && flutter test
```

## Build the web version

```sh
LIFF_ID=your-liff-id tools/build_web.sh   # leave LIFF_ID out for no LINE features
node tools/serve_web.mjs                  # http://localhost:8080, with the Azure headers
node tools/measure_load.mjs               # download size and load time in Chrome
```

Address options: `?lang=ja`, `?lang=en`, and `?debug=1` to show load time,
frame rate and LINE status on a phone.

## After changing things

| Change | Then |
|---|---|
| Text in `lib/l10n/*.arb` or `assets/data/*.json` | `.venv/bin/python tools/subset_fonts.py`. It fails if a font lacks a character. |
| Japanese text with kanji | Add its reading to `assets/data/furigana_ja.json` (screen text) or `furigana_data_ja.json` (cuts and questions), written ｜漢字《かんじ》. A test fails if a kanji has no reading. |
| Artwork | Convert the 3x PNG with `cwebp -lossless -z 9 -metadata none in.png -o assets/images/name.webp`. The original artwork, briefs and mockups are in git history at commit `0d3a650`. |
| Game feel | Edit `assets/data/tuning.json` |
| App icon or launch screen | `tools/make_icons.sh` (needs `ffmpeg`, macOS) |
| Store app ID | Edit `config/app_id.xcconfig`, the only place it is set |

## Code

| Folder | Contents |
|---|---|
| `lib/core` | Rules in plain Dart: hit testing, flight, steering, wind and birds, one round, a stage's questions and lives, levels, looks and perks, saved progress |
| `lib/game` | Flame: draws a round and passes it time and input |
| `lib/ui` | Flutter widgets: title, stage select, how to play, obstacles, play, result sheet, stage end, level up, outfits, origin, cut guide, master, settings and credits, furigana text, the leave-the-game card |
| `lib/platform` | LINE, saving, sound, opening web pages and start-up code |
| `tools/liff` | TypeScript bridge to LINE's LIFF SDK |

## Hosting and LINE

`.github/workflows/web.yml` tests, builds and deploys to Azure Static Web Apps.
Create the GitHub environments `development`, `review` and `production`. Give
each one a secret `AZURE_STATIC_WEB_APPS_API_TOKEN` and a variable `LIFF_ID`.
Pushes to `main` deploy to `development`. The others are started by hand.

In the LINE Developers Console, set the LIFF endpoint URL to the site root.

## Audio files needed

The game has no sound yet. These six files are needed. MP3 is fine for the
effects; use WAV for the music, because MP3 often leaves a gap when it loops.

| File | When it plays | Suggested length | Hook in code |
|---|---|---|---|
| `flap` | Every tap | Under 0.2 s, soft, since it repeats constantly | `FlightGame.flap`, [lib/game/flight_game.dart:133](lib/game/flight_game.dart#L133) |
| `correct` | Right answer | About 1 s | `_PlayScreenState._onPhase`, [lib/ui/play_screen.dart:176](lib/ui/play_screen.dart#L176) |
| `wrong` | Miss | About 1 s, gentle | Same call as `correct`, [lib/ui/play_screen.dart:176](lib/ui/play_screen.dart#L176) |
| `bump` | Hitting a bird | Under 0.5 s | `FlightGame._updateHints`, [lib/game/flight_game.dart:183](lib/game/flight_game.dart#L183) |
| `level_up` | Level up | 1 to 2 s | `_PlayScreenState._next`, [lib/ui/play_screen.dart:206](lib/ui/play_screen.dart#L206); new look after a stage, `_ScreensState._leaveStageEnd`, [lib/ui/app.dart:216](lib/ui/app.dart#L216) |
| `music` | During flights | 30 to 60 s, loops cleanly | Starts in `_PlayScreenState.initState`, [lib/ui/play_screen.dart:123](lib/ui/play_screen.dart#L123); stops in `dispose`, [lib/ui/play_screen.dart:152](lib/ui/play_screen.dart#L152) |

Every hook calls `Sound` in [lib/platform/sound.dart](lib/platform/sound.dart).
That class checks the mute setting, then passes the call to a `SoundPlayer`.
Today the player is `SilentPlayer`, which does nothing. To add sound, write a
real `SoundPlayer` and pass it to `Sound` where it is created, [lib/ui/app.dart:167](lib/ui/app.dart#L167).

## Open items

- E-REX's approval of `cuts.json` and `questions.json`, which are drafts.
- Audio files. Sound is wired and switched by settings; an audio package is
  added (and vetted) when the files arrive.
- E-REX's approval of the English cut names and chart labels.
- Approval of text written for phase 2 that was not supplied: the
  leave-the-game card, the e-rex.jp button, the stage 4 dish names in
  `questions.json`, and the readings added for 日本語, 作りました,
  しょうが焼き and 角煮.
- iOS and Android were built (iOS unsigned) but not run in phase 2.
- LIFF IDs from E-REX's own LINE business account.
