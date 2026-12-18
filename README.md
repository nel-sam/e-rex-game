# とんで！ブイブイ (Tonde! BuiBui)

A small learning game for E-REX. Players fly a winged pig, ブイちゃん, into the
right part of a cloud shaped like a butcher's chart. Built with Flutter and
Flame for iOS, Android and the web, including as a LINE Mini App.

Status: **milestone 5, polish.** All four stages, levels, outfits, the master
screen, settings (sound switch, Japanese or English, credits), screen
transitions, reduced motion and accessibility checks. Release preparation
comes next.
The brief is in `handoff/PROMPT.md`. Choices it left open are in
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
| Artwork | `tools/prepare_images.sh` (needs `cwebp`) |
| Game feel | Edit `assets/data/tuning.json` |
| Store app ID | Edit `config/app_id.xcconfig`, the only place it is set |

## Code

| Folder | Contents |
|---|---|
| `lib/core` | Rules in plain Dart: hit testing, flight, steering, wind and birds, one round, a stage's questions and lives, levels, looks and perks, saved progress |
| `lib/game` | Flame: draws a round and passes it time and input |
| `lib/ui` | Flutter widgets: title, stage select, how to play, play, result sheet, stage end, level up, outfits, cut guide, master, settings |
| `lib/platform` | LINE, saving, sound and start-up code |
| `tools/liff` | TypeScript bridge to LINE's LIFF SDK |

## Hosting and LINE

`.github/workflows/web.yml` tests, builds and deploys to Azure Static Web Apps.
Create the GitHub environments `development`, `review` and `production`. Give
each one a secret `AZURE_STATIC_WEB_APPS_API_TOKEN` and a variable `LIFF_ID`.
Pushes to `main` deploy to `development`. The others are started by hand.

In the LINE Developers Console, set the LIFF endpoint URL to the site root.

## Open items

- Final game title. 「とんで！ブイブイ」 is a working title.
- E-REX's approval of `cuts.json` and `questions.json`, which are drafts.
- Product photo, product name, description and links.
- Audio files. Sound is wired and switched by settings; an audio package is
  added (and vetted) when the files arrive.
- E-REX's approval of the English cut names and chart labels.
- The credits list fonts and engine only. Who drew ブイちゃん, and the origin
  page, wait for the materials.
- Final app ID, LIFF IDs and Azure details.
