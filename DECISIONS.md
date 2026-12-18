# Decisions

Choices made where the brief left room, with the reason for each.

## Game

- **Steering** works like a small joystick. Sliding more than 6 units from where
  the finger landed steers; 36 units is full speed. The centre follows long
  slides, so turning back is quick. Every touch also flaps.
- **A tap beside the pig makes that hop drift towards the tap**, by about a third
  of the distance and at most 40 units. Within 14 units of its middle it goes
  straight up. Added after the first feel test. The values are in `tuning.json`.
- **The chart grows to 1.4 times the mockup size**, because it was too small to
  aim at. It reaches that size 2 seconds before landing and then holds still. It
  moves slightly against the pig, so the outer cuts stay in reach, and returns to
  the mockup size for the result. Short screens use a smaller maximum, so that
  every cut still fits between the sign and the clouds.
- **How to play opens before the first flight** and adds a start button, which the
  mockup does not have. It can be opened again from the pause screen. Until
  saving exists (milestone 2), "first" means first since the game was opened.
- **Outfits and Cut guide are on the title screen but greyed out** until their
  screens exist.
- **The pig hovers until the first tap.** The approach timer starts then.
- **White lines between cuts count as no cut**, following the rule that only the
  cut under the centre of the reticle counts. They are about 3 units wide.
- **Missing the chart does not highlight the answer**, because the same question
  comes again.
- **"Every part of the chart must be reachable"** is applied to the eight cuts,
  not the cloud's face and tail. Reaching those would push the pig off screen.
  At the far left and right, its hand tips go about 8 units past the edge so
  that the outermost cuts can be reached.
- **The lock-on warning** is a second reticle that closes in over the last
  2 seconds, plus a small pulse.
- **Screen fitting:** 390 units wide, with the height following the phone. The
  sky, clouds and floor adapt. Screens 600 px or wider get a centred 390 x 844
  frame on brand green.
- **Text ignores the phone's font size setting** for now, so the fixed layouts
  cannot overflow. To be reviewed in milestone 5.

## Artwork and fonts

- **ō is missing from all the supplied fonts** but is used in `rōsu`. The subset
  script builds it from each font's own o and macron. The font licences allow it.
- **Zen Maru Gothic Black is not included yet**, as nothing in milestone 1 uses
  it. It would add about 80 KB.
- **`full_front` uses the happy face** for the cotton wings and golden pig, and
  matches the normal face for the others. The assembly test reflects this.
- Artwork is stored as lossless WebP. A sprite sheet was not worth it for 11
  small files.

## Web

- **Flutter's engine (CanvasKit) comes from Google's CDN**, Flutter's default. It
  is the largest download, and there it is served compressed.
- **The body font is also registered as "Roboto"**, because Flutter otherwise
  downloads Roboto from Google at startup.
- **No service worker.** File names contain content hashes, so long caching is
  safe and only the small entry files are checked on each visit.
- **No fallback to the home page.** The game has one address, so a missing file
  returns a real 404.
- **Flutter does not touch the address bar**, because LINE passes its login data
  in the URL and LIFF must read it first.
- **LIFF loads after the game's first frame** and only if a LIFF ID was built in.

## Packages

- `flame`: the game engine. `intl`, `flutter_localizations`,
  `flutter_web_plugins`: part of, or pinned by, the Flutter SDK.
- `@line/liff`, `esbuild`, `typescript`: the LINE bridge only. Installed with
  `--ignore-scripts`.
- `fonttools`: font subsetting at build time.
- No Material or Cupertino package. The game draws its own buttons, and leaving
  them out keeps the download smaller.
