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
  mockup does not have. It can be opened again from the pause screen. Once seen,
  this is saved.
- **Outfits is on the title screen but greyed out** until milestone 4.
- **Screen order:** title, then stage select, then how to play (first time only),
  then the stage. Quitting a stage, and the stage clear and failed screens, lead
  back to stage select.
- **Only stage 1 can be played in milestone 2.** Stages 2 to 4 show as locked,
  even after stage 1 is cleared, until milestone 3 builds them.
- **Progress within a stage is not saved.** Closing the game mid-stage starts that
  stage again next time. Found cuts, points and cleared stages are saved at once.
- **Points are counted and saved now** (2 per best answer), but levels only appear
  in milestone 4.
- **The pig hovers until the first tap.** The approach timer starts then.
- **White lines between cuts count as no cut**, following the rule that only the
  cut under the centre of the reticle counts. They are about 3 units wide.
- **Missing the chart does not highlight the answer**, because the same question
  comes again.
- **Result screens:** after the best answer the chart fades and the cut gets a
  green name tag that the pig stands on, as in mockup 05. After a wrong cut only
  the landed cut's name shows, plus the right cut's tag, as in mockup 07.
- **The wrong-answer text** reads 「ヒレは、ロースの内がわ。…」 in the mockup, which
  is the right cut's name followed by its description from `cuts.json`. A new
  text key, `aboutCut`, does this. In English the name, romaji and meaning come
  first, then the description.
- **Food pictures on the result screen** are shown when one of the cut's dishes
  has supplied art: とんかつ or カレー. Other cuts show none, as no other food
  art was supplied.
- **After the last answer of a stage** (cleared, or the last life lost) the button
  reads つぎへ, a new text key, and leads to the stage clear or failed screen.
- **Stage clear and stage failed** have no mockup. They use the stage's sky, an
  outlined heading, ブイちゃん (happy or "oops"), and a white sheet with the
  stage name, the guide count and two buttons. Clear: ステージ, もう一度あそぶ.
  Failed: もう一度ちょうせん, もどる. The LINE share button is not added yet,
  because there is no approved share message.
- **Stage select cards** show the pig looks from the mockup (stage 4 as a
  silhouette while locked). They are decoration, not the player's outfit. The
  white example chip shows ロース and ヒレ for stages 1 and 2, as in the mockup,
  and the first question of the stage for stages 3 and 4.
- **Cut guide:** cuts not found yet are pale grey on the chart, without a name,
  as in mockup 20. Cards follow the order of `cuts.json`.
- **Screen reader text** "ロック中" / "Locked" is a new key, for locked stages.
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
- Artwork is stored as lossless WebP. A sprite sheet was not worth it for 23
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

## Saving

- **Progress is one small JSON record** with a format version, saved under the
  key `progress` (local storage on the web). Damaged or unversioned data starts
  fresh. A save from a newer version keeps the fields this version knows.
- If storage is unavailable, as in some private browser windows, the game still
  runs and forgets progress when closed.

## Packages

- `shared_preferences` 2.5.6 (flutter.dev): saving on the device. Vetted on
  2026-12-18: verified publisher, maintained since 2017, BSD-3-Clause. The one
  known advisory affected only `shared_preferences_android` 2.3.3.
- `flame`: the game engine. `intl`, `flutter_localizations`,
  `flutter_web_plugins`: part of, or pinned by, the Flutter SDK.
- `@line/liff`, `esbuild`, `typescript`: the LINE bridge only. Installed with
  `--ignore-scripts`.
- `fonttools`: font subsetting at build time.
- No Material or Cupertino package. The game draws its own buttons, and leaving
  them out keeps the download smaller.
