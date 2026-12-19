# Phase 2 prompt: とんで！ブイブイ

The game from the original brief (`handoff/PROMPT.md`) is already built. This phase adds what that brief left out. **Extend the existing app. Do not rebuild, restructure or re-scaffold it.**

New files are in `handoff-phase2/` at the root of this repository. It contains only additions, and nothing in it replaces the original `handoff/` folder.

## 1. Ground rules

- The original brief still applies, except where this one says otherwise.
- The existing code is the starting point. Follow its structure, naming, state management and asset-loading approach.
- Do not change gameplay, physics, scoring, unlock rules, questions or cut data. Do not reset values that have been tuned since phase 1.
- Players' saved progress must keep working. If saved data has to change, add a migration and test it.
- If something here already exists in the app, compare it and keep the better match to the mockups. Do not create a second version.
- If the code differs from the original brief, assume it was deliberate. Mention it and leave it alone.
- Keep first-load size and time about the same. New pages and their images load only when opened.

## 2. Before changing anything

1. Read the code, `README`, `DECISIONS.md` and recent commits. Run the app and all tests, and record the results as your baseline.
2. Compare the app with section 4 below. Make a short table: item, current state (missing, partly done, done), and what you plan to do.
3. Show me the table and your plan, then **wait for my go-ahead**.

Work on a new branch, with a separate commit for each item.

## 3. What is in `handoff-phase2/`

| Path | What it is |
|---|---|
| `handoff-phase2/reference/screens/` | Updated mockups for every game screen, at 2x. All of them now show furigana; screens 17 and 23 are the new pages. These replace the phase 1 screenshots as the visual reference. |
| `handoff-phase2/reference/html/` | All 23 mockups as web pages. Read them for exact sizes, positions and colours. For measurements only: do not copy their markup into the app. |
| `handoff-phase2/assets/svg/`, `handoff-phase2/assets/png/` | New artwork: signs, icons, arrows, effects, sun and stars. PNGs are 3x (icons 4x; full-screen effects and star fields 2x). |
| `handoff-phase2/assets/svg/characters/gold/`, `handoff-phase2/assets/png/characters/gold/` | Updated golden pig (きんのぶた) artwork. **Replaces** the phase 1 files of the same names. |
| `handoff-phase2/assets/svg/characters/origami/`, `handoff-phase2/assets/png/characters/origami/` | Updated origami-wings outfit artwork. **Replaces** the phase 1 files of the same names. |
| `handoff-phase2/assets/origin/character_sketch.jpg` | The original pencil drawing ブイちゃん is based on, by the owner's daughter. |
| `handoff-phase2/assets/l10n/new_strings_ja.arb`, `new_strings_en.arb` | New text only. **Merge these into the app's existing language files.** Keep any existing text if a key is already there, and tell me about the conflict. |
| `handoff-phase2/assets/data/level_up_text.json` | Level-up messages for the five unlockable outfits. |
| `handoff-phase2/assets/l10n/furigana_ja.json` | Readings for every Japanese interface string that contains kanji, keyed like the language files, phase 2 strings included. |
| `handoff-phase2/assets/data/furigana_data_ja.json` | Readings for the Japanese cut descriptions, questions and outfit text in the data files. |
| `handoff-phase2/assets/brand/` | The logo files from phase 1, included so the HTML mockups display correctly. |

Copy what the app needs into its own asset folders. The shipped app must not load from `handoff-phase2/`.

## 4. What to add

### A. Character origin page (screen 23)

Shows the daughter's drawing next to the finished ブイちゃん.

- The mockup is 860 wide. On a phone, stack it in one scrolling column: title, drawing with its credit, large ブイちゃん, the five feature labels, then the strip of three poses. On wide screens, keep it inside the game's existing portrait frame.
- Show the whole drawing without cropping, in a white photo-style frame with the slight tilt from the mockup. Never redraw, recolour or clean it up.
- Always show the credit (`originCredit`) with the drawing.
- Open it from a link (`originLink`) on the outfits screen and from the credits in settings. It is never locked.

### B. Obstacles page (screen 17)

Explains wind and birds. The original brief called screen 17 a reference sheet; it is now a page in the game.

- On a phone, stack it in one scrolling column: title, wind card, bird card, the four stages as a 2 x 2 grid, then the two helpful outfits.
- Open it from the how-to-play page and the pause menu. Returning to a paused game must leave it exactly as it was.
- If the player has not unlocked a helpful outfit, show its silhouette instead of the artwork.
- Text: `obstaclesTitle`, `windBody`, `birdName`, `birdBody`, `noObstacles`, `helpsBirds`, `helpsWind`, plus the existing wind, bird, stage and outfit names.

### C. Level-up messages

Show the outfit's `levelUpName` and `levelUpText` from `level_up_text.json` when it unlocks. Level-ups without a new outfit keep their current behaviour.

### D. Answer screen text

- Stage 4 best-answer screen: show `perfectFor` with the dish name above the cut name, as in screen 11.
- Miss screen: show `cutIntro` followed by the best cut's description, as in screen 07.
- Cuts not yet found use `unknownCut`.

### E. Supplied artwork

The original pack did not include these drawings, so the app may have its own versions. Where they differ from the mockups, replace them with the supplied files:

- **Price-tag signs:** `ui/sign_name` for cut names and `ui/sign_question` for longer questions. They are blank, so place live text on top. Use dark strings on the morning and sunset skies and light strings on the night and space skies.
- **Steering arrows:** white normally, green when showing which way to go. The yellow version is for the how-to-play page. Mirror them for left.
- **Icons:** back, pause, check, lock and the level arrow.
- **Effects:** flap lines, the fall arrow after a bump, and the green rays on the level-up and master screens.
- **Confetti:** `effects/confetti` is the still arrangement, for reduced motion. Otherwise animate the `confetti_piece` files.
- **Skies:** the sun, and the star fields for night, space and the cut guide.
- **Flight trail** (drawn in code): round dots 7 units wide, spaced 19 units apart, white for the pig and yellow for an approaching bird.

### F. Golden pig in E-REX Premium colours

The golden pig (きんのぶた), the top outfit, now wears E-REX's Premium line colours: **a black T-shirt (`#1C1719`) with gold lettering and collar line (`#E8B84A`)**. Its sleeves are black too. Its wings are now black and gold as well: black outer feathers (`#1C1719`), gold inner feathers (`#E8B84A`) and pale gold tips (`#F7DC8E`), replacing the old teal and cream. The body, crown and everything else are unchanged.

- Replace the app's golden pig artwork with the supplied `characters/gold` files. This includes `wing`. Keep the same file names, pivots and layer order as phase 1.
- Wherever the golden pig is shown on a dark background, make sure the black shirt stays visible. On the outfits sheet (screen 22) its card is now pale gold (`#FFF3C4`) with dark text, instead of dark green.
- Locked silhouettes do not change.
- If players already have the golden pig unlocked, it simply appears in the new colours. No save-data change is needed.

### G. Origami-wings outfit (level 12) in E-REX colours

This outfit drops its Japanese-flag theme and becomes a girl, so three of the six looks are girls (cotton, butterfly and origami) and three are boys.

- **Headband:** the red circle is replaced by the green E-REX symbol (`#61BD38`).
- **Wings:** green-based. Dark green top flap (`#2B7312`), green main panel (`#61BD38`) with a white E-REX symbol, and a pale green lower flap (`#DDF1D3`). The red dots are gone.
- **Girl details:** eyelashes on the front views, and a green bow on the side of the headband, visible from the front and back.
- Replace the app's origami artwork with every supplied `characters/origami` file, including `wing`. Keep the same file names, pivots and layer order.
- The perk, name and unlock level do not change.

### H. Furigana (ふりがな)

Children will play this, so every kanji in the Japanese text gets its reading in small hiragana above it. Most of the text is already in kana and needs nothing.

**Where it applies:** all Japanese text the player reads, including buttons, the price-tag sign, cut descriptions, questions, outfit names and messages, and the two new pages. It does not apply to the E-REX logo, the daughter's drawing, or the English version.

**Readings**

- Use only the supplied readings. They mark each reading as `｜漢字《かんじ》`. Never generate readings automatically, because tools often get food words such as 脂 and 角煮 wrong.
- Removing the marks must give exactly the text the app shows now. If any string differs, or any Japanese text with kanji has no reading, list it for me instead of guessing.
- Store the readings so changing a string does not need a code change, like the rest of the content.
- E-REX has not approved the draft text yet, so keep the readings next to the text they belong to, ready to update together.

**Display**

- Flutter has no built-in furigana, so build one reusable text widget for it and use it for all Japanese text. If you consider a package instead, check it supports iOS, Android and Web, is maintained, and meets every rule here.
- The reading is centred above its kanji at about half the text size, never smaller than 8 logical pixels.
- A long reading may extend over the kana next to it. It must never spread the kanji apart: see 成長 and 商品 in screens 21 and 22.
- Each annotated phrase lays out as one piece of text: it must not break apart in rows, or pick up gaps in buttons and other spaced layouts.
- Leave enough line height that readings never touch the line above, and check that nothing clips in fixed-size areas, especially the price-tag sign, buttons and chips, at 360 x 640.
- Screen readers read the plain text once, without the readings.

**Setting**

Add a ふりがな on/off switch to settings (`furiganaSetting`), on by default and saved with the player's progress. Turning it off removes the readings and the extra line height. Show it only when the game is in Japanese.

### I. Screen-reader labels

Use the `a11y…` text for the pause button, bird warning, lives, level progress, chart, drawing and locked items, in both languages.

### J. Visual check

Compare every screen with its HTML mockup at 390 x 844 and fix clear differences in layout, spacing, colour and type. Do not redesign anything. List any difference you leave in place, and why.

## 5. Done when

- Every item in section 4 works in Japanese and English on Web and Android. iOS needs a Mac; if you are not on one, say clearly that it was not built.
- All phase 1 tests still pass, with new tests for saved progress from phase 1, matching keys in both language files, pausing and returning through the obstacles page, and locked outfits staying hidden.
- The two new pages scroll correctly with no cut-off text at 360 x 640, 390 x 844 and 430 x 932, and in a desktop browser.
- Any subsetted fonts are rebuilt to include the new text, with no missing characters.
- Every Japanese string with kanji has a reading, and removing the marks gives the current text, checked by a test. Add a visual check of a furigana screen with the setting on and off.
- `flutter analyze` is clean, and first-load size is reported before and after.
- The README and `DECISIONS.md` are up to date.

Finish with a short summary: what changed, what you tested, what you did not test, and anything that needs my decision. Never claim something works if you did not run it.

## 6. Still waiting on E-REX: do not guess

Approval of the draft text (including the new level-up messages), product details and links, and audio files. Keep hiding or omitting these as the app does now.

Start with section 2.
