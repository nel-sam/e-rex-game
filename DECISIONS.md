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
- **Screen order:** title, then stage select, then how to play (first time only),
  then the stage. Quitting a stage, and the stage clear and failed screens, lead
  back to stage select.
- **Progress within a stage is not saved.** Closing the game mid-stage starts that
  stage again next time. Found cuts, points and cleared stages are saved at once.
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

## Stages 2 to 4

- **Answer screens:** stages 1 and 2 use mockup 05 (せいかい！, the pig on the
  cut's tag). Stages 3 and 4 use mockup 11 (ベスト！, the best cut in solid green
  and other accepted cuts in pale green, the pig above the chart). The brief asks
  for mockup 11 in stage 4; stage 3 follows it too, because its questions also
  have other accepted cuts.
- **The small green line above the cut name in mockup 11** (「カレーにぴったり」)
  has no text key and the data has no dish name per question, so it is not
  shown. ずかんに登録したよ shows there on a first find, as in mockup 05.
- **Other accepted cuts** are listed under この部位でも、おいしい in stage 4, as in
  mockup 11. In stage 3 that wording would not fit trait questions, so the cut's
  recommended dishes are shown instead.
- **Also correct (no mockup):** heading それもあり！ in yellow, the chart as in
  mockup 11, and a sheet naming the landed cut, then ベストは「…」 with the best
  cut's description. The question moves on. The cut is not added to the guide,
  because only best answers are.
- **Wind** is announced for 0.8 seconds (tuning.json), with gust lines and leaves
  fading in, before it pushes. A green arrow shows which way to steer, as in
  mockup 13. Each gust picks a random direction.
- **Birds** fly in at about the pig's height, at most 2 at once. They wait off
  screen while their warning sign shows. **No new birds come in the last 3.2
  seconds** (lock-on plus warning time), so the landing stays the player's own.
  While stunned the pig shows its front ("oops" face), as in mockup 15, and taps
  and steering do nothing. It blinks during the safe period after.
- **Hints:** the wind and bird hints show the first time each obstacle appears,
  and this is saved. The bump hint shows after every bump, because it explains
  what just happened.
- **Skies:** sunset has a plain sun circle (no artwork was supplied); night has
  stars and the moon; space has stars and the planet, and no clouds. Ropes, the
  counter and the tap hint are white on the night and space skies.
- **"Every part of the chart must be reachable"** is applied to the eight cuts,
  not the cloud's face and tail. Reaching those would push the pig off screen.
  At the far left and right, its hand tips go about 8 units past the edge so
  that the outermost cuts can be reached. When `chartEndScale` makes the chart
  wider than the pig can reach, the chart moves further against the pig than
  `chartPan` says, just enough to keep every cut in reach (0.70 instead of
  0.25 at 1.9 on a 390-wide phone).
- **Aim help:** a landing within `targetMargin` chart units (6) of the target
  cut counts as on it, even if it is in a neighbouring cut or a gap. It helps
  only with the target, never with a wrong cut. 0 turns it off.
- **The lock-on warning** is a second reticle that closes in over the last
  2 seconds, plus a small pulse.
- **Screen fitting:** 390 units wide, with the height following the phone. The
  sky, clouds and floor adapt. Screens 600 px or wider get a centred 390 x 844
  frame on brand green.
- **Text ignores the phone's font size setting.** Every screen is a fixed
  layout scaled to the phone, like a picture book, and larger text would
  overflow the signs, cards and chart. Reviewed in milestone 5 and kept;
  instead, body text is at least 13 units and the contrast of every text
  colour on its background is tested (4.5:1).
- **Wide screens:** tablets and desktop browsers get the centred portrait frame.
  The phone apps are locked to portrait; a phone browser held sideways gets the
  same frame, small.

## Levels and outfits

- **Level** = 1 + points ÷ `pointsPerLevel`, up to `maxLevel`. "あとNつ正解で"
  counts best answers (2 points each), rounded up.
- **The level-up screen appears every time the level rises**, after the result
  sheet and before the next question. Levels with no new wings show the worn
  look and a single つぎへ button. Levels without wings had no mockup.
- **Names and perk texts come from `tuning.json`.** Mockup 18 shows
  「もこもこ わた羽」 and a longer perk text, which are example data.
- **つけてとぶ puts the new look on at once.** Its perk applies from the next
  question. あとで keeps the current look; the new one waits in the outfit screen.
- **Perks multiply the values in `tuning.json`**: gravity, flap, steering and
  wind push. Only the worn look's perk applies.
- **Finishing all four stages unlocks the golden pig** even below level 20. That
  is announced after the stage clear screen, on the level-up screen without the
  level line, headed 「あたらしい羽をゲット」.
- **The 部位マスター screen** follows (once) when every stage is done and every cut
  found, whichever comes last, including after a replayed stage. The guide then
  gets a 部位マスター！ button in place of its "collect them all" line. Its
  もう一度あそぶ link goes to stage select.
- **The game lists no products** (decided 2026-12-19, to keep store review
  simple). The mockups' product photo, name, text and buttons are left out, and
  `productUrl` is gone from `cuts.json`. The master screen links to
  https://e-rex.jp/ instead.
- **Every web page is asked for first**, because children may play: a card
  says the player is leaving the game and to look with a grown-up, with ひらく
  and やめる. The web build opens the page in a new tab (LINE's own browser
  inside LINE); the iOS and Android apps open the phone's browser through
  `url_launcher`.
- **Pictures of looks are put together from parts** (front, wing) with the
  happy face, as in mockups 18, 19 and 22. Locked looks in the outfit screen are
  `full_front` filled with one flat colour, as the brief says.
- **The title and how-to screens keep the first look**, as in their mockups.
  Flight, results, stage end and the outfit screen show the worn look.
- **Saving:** `wearing` and `masterShown` were added to version 1 without a new
  version number. Older saves lack them and read as the first look and not
  shown.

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

## Language, settings and sound

- **Japanese is always the default.** The device language is not used (the
  brief said to use it). English is chosen in settings and saved; `?lang=en`
  or `?lang=ja` on the web overrides the setting, for demos.
- **Settings** open from a gear at the top right of the title screen: sound
  on or off, 日本語 or English, furigana (Japanese only) and credits.
- **In English, cut names are translated everywhere, the chart included**
  (decided during milestone 5; the brief kept the Japanese name as the
  learning target). The sign, result sheet and guide show the English name
  with the Japanese name and its romaji underneath. The English names come
  from `cuts.json`, and the two-line chart labels (`labelLinesEn`) were added
  to the app's copy of `chart_regions.json`. Both need E-REX's approval. English
  labels shrink to fit their cut.
- **Sound is wired but silent.** Flaps, answers, bumps, level ups and music
  during flights go through `lib/platform/sound.dart`, and the mute switch
  works, but no audio package is included until the audio files exist. Settings
  says 「おとは じゅんびちゅう」 under the switch meanwhile.
- **The font licences (SIL OFL)** are shipped in `assets/licenses` and listed
  with the other licences (see Phase 2).
- **Japanese line breaks** come from the data, which breaks lines by hand. A
  test checks that no line is too long for its box, so none wraps by itself in
  the middle of a word. The question sign shrinks text instead of wrapping.
- **Motion:** screens fade in (0.22 s), and the level-up and master pictures
  pop in. With the phone's reduced motion setting, both are instant, and the
  floating, wing beats, tilt and blinking stop, as before.

## Saving

- **Progress is one small JSON record** with a format version, saved under the
  key `progress` (local storage on the web). Damaged or unversioned data starts
  fresh. A save from a newer version keeps the fields this version knows.
- Settings (`language`, `muted`, `furigana`) are saved with progress.
  `furigana` was added in phase 2 without a new version number; older saves
  lack it and read as on. A test loads a phase 1 save.
- If storage is unavailable, as in some private browser windows, the game still
  runs and forgets progress when closed.

## Phase 2

- **Furigana** sit over every kanji in Japanese, on by default, with an
  オン/オフ switch in settings that shows only in Japanese. Readings are kept
  apart from the text, in `furigana_ja.json` (screen text, by string key) and
  `furigana_data_ja.json` (cuts and questions), written ｜漢字《かんじ》. At run
  time the shown text is matched to a reading: the whole string, then strings
  with placeholders, then the longest known pieces inside it. Text with no
  match shows plain. A test checks that every kanji in the language files and
  data has a reading. The reading is half the text size, at least 9, and adds
  no width, so lines break as before. Screen readers get the plain text once.
  Readings were added for 日本語, 作りました, しょうが焼き and 角煮.
- **Level-up messages** come from `level_up_text.json`; a look without one
  falls back to its name and perk.
- **Stage 4's answer screen says which dish the cut suits** (「カレーにぴったり」).
  The dish comes from a new `dish` field in `questions.json`, taken from each
  question's own wording. The questions themselves are unchanged.
- **Screen-reader labels** use the supplied strings. A bird warning is also
  announced as it appears.
- **The golden pig** uses E-REX Premium colours. On the dark skies of stages 3
  and 4 it gets a thin white outline, as gold on navy was hard to see.
- **The origami wings** use E-REX colours.
- **Supplied artwork** replaces the drawn steering, wind and fall arrows, the
  flap lines, the sun, the star fields and the confetti. The level-up rays and
  the small icons stay drawn in code: the supplied rays file has a fixed disc
  baked in, and the icons already match the supplied art.
- **Confetti** falls over right answers (mockups 05 and 11) and on the master
  screen. With reduced motion, the supplied still arrangement shows instead.
  Its pieces load when a flight starts, not on the first visit.
- **The origin page** (mockup 23) opens from a button on the outfit screen and
  from the credits. The drawing is a byte-for-byte copy of the supplied file
  and loads only when the page opens.
- **Licences are tucked away.** They are needed for the open-source parts the
  app ships, but the credits now show only who drew ブイちゃん, the fonts and the
  engine, with a small ライセンス link. Its list shows package names, and each
  opens to its full licence.
- **The obstacles page** (mockup 17) opens from a button on how to play and
  from the pause menu. During a flight it opens only while paused, over the
  game, so the game stays exactly as it was. Its helpful outfits come from
  the outfits' perks (bird steering, less wind drift), so they follow
  `tuning.json`. Locked ones show as a flat silhouette, like the outfit screen.
- **Screen 22 is a reference only.** No page was made for it; the outfit
  screen's gold card became pale gold to match it. `growthTitle` is in the
  language files but unused.
- **First visit on the web** (`tools/measure_load.mjs`, same machine, before =
  milestone 5 at `ce60321`): 4G 2,355 KB in 41 requests, playable in 3.04 s,
  became 2,387 KB in 47 requests, 3.18 s. Slow 4G: 13.19 s became 13.48 s. The
  extra requests are the two readings files, the level-up messages and three
  small arrow and flap images used in the first flight.
- **Differences from the mockups left in place** (checked at 390 x 844):
  the outfit screen has no background clouds; the master screen has no
  product block (see Levels and outfits); how to play has the obstacles button,
  which mockup 03 predates; pig and bird positions in flight follow the game,
  not the mockup.

## Packages

- `shared_preferences` 2.5.6 (flutter.dev): saving on the device. Vetted on
  2026-12-18: verified publisher, maintained since 2017, BSD-3-Clause. The one
  known advisory affected only `shared_preferences_android` 2.3.3.
- `url_launcher` 6.3.3 (flutter.dev): opens e-rex.jp from the iOS and Android
  apps. Vetted on 2026-12-19: verified publisher, maintained since 2017,
  BSD-3-Clause, no known advisories for it or its platform packages. The web
  build keeps its own `window.open`; the package adds 1 KB to the first visit.
- `flame`: the game engine. `intl`, `flutter_localizations`,
  `flutter_web_plugins`: part of, or pinned by, the Flutter SDK.
- `@line/liff`, `esbuild`, `typescript`: the LINE bridge only. Installed with
  `--ignore-scripts`.
- `fonttools`: font subsetting at build time.
- No Material or Cupertino package. The game draws its own buttons, and leaving
  them out keeps the download smaller.
