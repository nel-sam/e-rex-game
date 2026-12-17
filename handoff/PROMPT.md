# Build prompt: とんで！ブイブイ (Tonde! BuiBui)

You are building a small, polished 2D mobile game for E-REX, a premium pork producer in Japan. Players learn the Japanese cuts of pork by flying a cute winged pig, ブイちゃん (Bui-chan), into the right part of a cloud shaped like a butcher's chart.

Build it with **Flutter and the Flame engine**, from one codebase, for **iOS, Android and Web**. Do not add Windows, macOS or Linux support.

All design decisions, artwork, text and data are in the `handoff/` folder at the root of this repository. Use them. Do not redraw, restyle or replace them.

## 1. Read these first

| Path | What it is |
|---|---|
| `handoff/reference/screens/*.png` | Approved mockups at 2x (390 x 844 design size). **The visual source of truth.** |
| `handoff/assets/svg/`, `handoff/assets/png/` | Artwork. PNGs are 3x with transparent backgrounds. |
| `handoff/assets/brand/` | E-REX logo and green symbol. Never recolour, stretch or redraw them. |
| `handoff/assets/fonts/` | Mochiy Pop One (headings) and Zen Maru Gothic Bold/Black (body), with OFL licences. |
| `handoff/assets/data/chart_regions.json` | Polygon, colour and label position for each cut on the chart. |
| `handoff/assets/data/cuts.json` | Names, descriptions and dishes for the 8 cuts. |
| `handoff/assets/data/questions.json` | Questions for stages 3 and 4. |
| `handoff/assets/data/tuning.json` | Starting values for physics, rules, obstacles and wing upgrades. |
| `handoff/assets/l10n/app_ja.arb`, `app_en.arb` | All interface text in Japanese and English. |

Look at every mockup before writing code. Screens 12, 17 and 22 are reference sheets, not screens in the game.

Copy what the app needs into the project's own asset folders. Nothing in the shipped app may load from `handoff/`.

## 2. How to work

- Work in the milestones in section 12, in order. **Stop at the end of milestone 1** and wait for my test results.
- Before adding a package, check that it supports iOS, Android and Web and is actively maintained. Use the current stable Flutter and Flame releases, and pin versions.
- If something is unclear, choose the simplest option that fits the mockups and note it in `DECISIONS.md`. Only stop to ask if a wrong guess would be expensive to undo.
- Never invent facts about pork, prices, products or E-REX. Missing content stays hidden or clearly marked as a placeholder.
- Keep the code simple. No backend, accounts, ads, analytics or in-app purchases.

## 3. Project setup

- Create the project for iOS, Android and Web only. There should be no desktop folders.
- Suggested package name: `tonde_buibui`. Suggested app ID: `jp.erex.tondebuibui`. Keep the ID in one documented place, because I must confirm it before store release.
- Phones are locked to portrait.
- Use Flame for the flight gameplay. Use normal Flutter widgets for the HUD, menus and result sheets, so Japanese text stays sharp and accessible.
- Keep game rules (scoring, unlocking, question selection, hit testing) in plain Dart, separate from Flame and from widgets, so they can be unit tested.
- Load cuts, questions and tuning values from the data files. Changing a question must not need a code change.
- Save progress on the device only. Include a save-format version number.

## 4. Core gameplay

The player sees ブイちゃん **from behind**, flying towards the pig-shaped cloud.

1. A butcher's price tag hangs from the top of the screen with the cut name or question.
2. ブイちゃん constantly falls. **Tap anywhere to flap** and rise. **Slide a finger left or right to steer.** One finger must be able to do both comfortably.
3. The cloud chart starts slightly small and grows as ブイちゃん approaches, over the time in `tuning.json`.
4. A round reticle floats a fixed distance above the pig and shows where it will land. It stays on top of the chart.
5. **The pig passes in front of the cloud and does not touch any cut during the approach.** Only the cut under the centre of the reticle at the end of the approach counts as the answer. This is essential: otherwise players would hit lower cuts on the way to higher ones.
6. During the last 2 seconds the reticle closes in or pulses, so the landing never feels sudden.
7. Landing on no cut: show `missedChart`, lose no life and repeat the same question.

Other rules:

- Test hits against the polygons in `chart_regions.json`, transformed to match the chart on screen.
- Keep the pig inside the screen. Falling to the bottom is never fatal: it bobs on the clouds until the player flaps.
- Every part of the chart must be reachable by the reticle on every supported screen size.
- Keyboard for desktop browsers: Space or Up to flap, Left and Right or A and D to steer, Escape to pause.
- Make movement independent of frame rate, and pause automatically when the app goes to the background.

The mockups do not show how landing works, so treat this section as the rule.

## 5. Stages

| Stage | Sky | Question | Cut names on chart | Obstacles |
|---|---|---|---|---|
| 1 | Morning | Cut name | Shown | None |
| 2 | Sunset | Cut name | Hidden | Wind |
| 3 | Night | Trait | Hidden | Birds |
| 4 | Space | Dish | Hidden | Wind and birds |

- Stages 1 and 2 ask for all 8 cuts once each, in random order.
- Stages 3 and 4 ask every question listed for that stage, in random order. The counter must show the real total, so "4/8" in a mockup becomes, for example, "4/5".
- Finishing a stage unlocks the next one. Finished stages can be replayed.
- The player has 3 lives per stage, drawn as pig noses. A wrong cut costs one. At zero, show a gentle "try again" screen and restart the stage, keeping all levels and discoveries.
- Obstacles begin a few questions into the stage, as set in `tuning.json`, so players meet one new idea at a time.

**Wind:** show the gust and leaves just before it pushes. It drifts the pig sideways and tilts it slightly. The player steers the other way.

**Birds:** a yellow warning sign appears at the screen edge, level with the bird's path, before the bird flies in. Touching one shows ごっつん！, makes the pig drop a little and stuns it briefly, followed by a short safe period. **Bumps never cost a life.** In space, birds wear helmets.

The first time each obstacle appears, show its hint text.

## 6. Answers and rewards

- **Best answer:** full points. Show the correct or best screen, the cut's description and its dishes.
- **Also correct** (`alsoCorrect` in the data): fewer points and no life lost. Show `alsoCorrectTitle` and tell the player which cut is best.
- **Wrong:** show where they landed, highlight the best cut on the chart, remove one life and repeat the same question.
- On the stage 4 answer screen, highlight the best cut in solid green and other accepted cuts in pale green, as in screen 11.
- The first time a player gives a cut as the best answer, add it to the cut guide. Cuts not yet found show as ？？？.
- Points raise the player's level. New wings unlock at the levels in `tuning.json`, each with a small flying perk. Only the look being worn applies its perk.
- The golden pig unlocks at level 20 **or** when all four stages are complete, whichever comes first.
- When all four stages are complete and all 8 cuts are found, show the 部位マスター screen once. It can be opened again from the cut guide.

## 7. Screens

Match these to the mockups in layout, spacing, colour and type: splash (01), title (02), how to play (03, shown on first play and available later), stage select (08), gameplay (04, 06, 09, 10, 13 to 16), correct (05), best (11), miss (07), level up (18), outfits (19), cut guide (20), and master (21).

These have no mockup, so design them in the same style: pause, stage clear, stage failed, settings (sound, language, credits) and "also correct".

The mockups show example data. Lives, levels, counters and unlocked items must come from the real game state.

## 8. Visual style

- Design size is 390 x 844. Scale to other phones while respecting safe areas, and keep important controls away from notches and home indicators.
- On wide screens, show the game in a centred portrait frame on a plain brand-coloured background. Never stretch it.

| Use | Colour |
|---|---|
| Outlines and text | `#1C1719` |
| Brand green, main buttons, highlights | `#61BD38` |
| Small green text on white | `#2B7312` |
| Pale green chips and panels | `#DDF1D3` |
| Warm off-white | `#F5EDEA` |
| Yellow accents | `#FFCB3D` |
| Morning / sunset / night / space sky | `#A9E0EC` / `#FFB59A` / `#39447F` / `#1B1B33` |
| Cut guide background | `#1F3B2C` |

- Outlines are 4 units thick. Main buttons are pills with a solid 6-unit shadow straight down that compresses when pressed. No gradients, blurred shadows, glossy effects or emoji.
- Put black text on green buttons, not white.

### Character parts

The character canvas is 300 x 240 units. Wings are separate so they can flap. The wing image is 110 x 150 units and is drawn for the character's right side **on screen**; mirror it for the left. Its pivot (where it joins the body) is at (24, 94) from its top-left corner.

| View | Right pivot on character canvas | Left pivot | Layer order |
|---|---|---|---|
| Front | (220, 156) | (80, 156) | Wings behind body |
| Back | (180, 156) | (120, 156) | Wings in front of body |

When mirrored, the wing pivot is at (86, 94). During play, draw the character canvas about 220 design units wide (smaller on arrival and result screens, as in the mockups). With wings at rest, the result must match `full_front` and `full_back` exactly. Check this before animating. Use `full_front` filled with one flat colour for locked outfits.

### Cloud chart

Draw `cloud_base`, then the cut regions, then `cloud_face`. The chart image covers x -16 to 404 and y 10 to 270 in the coordinates used by the polygons. At full size on the 390 x 844 screen, a chart point (x, y) sits at (8 + 0.984x, 172 + 0.984y), or 186 instead of 172 when the larger question sign is used. Add the solid offset shadow under the cloud that the mockups show.

### Motion and sound

- Wings beat on each tap, with a light squash and stretch. Idle screens have a gentle float. The pig leans in the direction it steers.
- Respect the system's reduced-motion setting: remove floating, confetti and tilting, but keep the gameplay.
- Add support for music, flap, correct, wrong, bump and level-up sounds, plus a mute switch. No audio files are supplied, so ship silently until I provide them. Browsers only allow sound after the first tap.

## 9. Language

- Japanese is the default and the priority. English is available for portfolio visitors. Pick the device or browser language on first launch, allow changing it in settings, and support `?lang=en` and `?lang=ja` on the web.
- In English, keep the Japanese cut name as the learning target, with its romaji and English meaning underneath. Japanese and American cuts do not match exactly, so do not present the English name as an exact equivalent.
- Control Japanese line breaks so words never split awkwardly. Check both languages for overflow on a 360-wide phone.

## 10. Web, LINE and hosting

The web build is one site used in two ways: in any browser, and inside the LINE app as a LINE Mini App. Planned address: `https://game.e-rex.jp`, served from the site root.

**Load speed is the biggest technical risk.**

- Target: playable within 5 seconds on a mid-range phone on mobile data, for a first visit.
- The supplied fonts are several MB each. Subset them during the build to the characters the app actually uses, plus all kana and basic Latin, and make it easy to re-run when text changes. Fail the build if any displayed character is missing.
- Pack and compress artwork sensibly, and load only what the first screen needs at startup.
- Show a lightweight HTML loading screen with the E-REX logo immediately, before Flutter starts.
- Start with Flutter's default web build. Only use the WebAssembly build if you measure a real benefit on phones, including iPhones.

**LINE (LIFF)**

- Put all LINE features behind one small Dart interface, with separate web and mobile implementations chosen at compile time. The mobile builds must contain no web-only code.
- On the web, write a very thin TypeScript file using LINE's official `@line/liff` npm package. It does three things only: start LIFF, report whether the game is running inside LINE, and share a result. Pass only simple values between Dart and TypeScript.
- Do not use the `flutter_line_liff` community package.
- Use `@line/liff` **2.31.1 or later**, pinned. Versions 2.20.0 to 2.31.0 have a security flaw and are restricted by LINE. Check LINE's release notes for the current version. Include only the LIFF features used.
- The game must never wait for LIFF. If it is slow, missing or fails, the game runs normally and the LINE share button stays hidden.
- Never require a LINE login. The LIFF ID comes from build configuration, with separate values for development, review and production. With no ID set, skip LIFF completely.
- On iOS and Android, sharing uses the phone's normal share menu.

**Azure Static Web Apps**

- Add a `staticwebapp.config.json`. Cache versioned images and fonts for a long time, but always revalidate the HTML, bootstrap, service worker and manifest files so players never get stuck on an old version.
- If you add a fallback to the home page, exclude asset and script files so a missing file returns a real 404.
- Add a GitHub Actions workflow that tests, builds the web version and deploys it. Keep the deployment token in GitHub secrets.

## 11. Stores, privacy and product links

- Present this as a learning game. Product links stay secondary and never interrupt play, because Apple rejects apps that are mainly marketing.
- All product links and product details come from one configuration file. They are not available yet, so **hide the product buttons and the product block on the master screen until real values exist**. Do not ship placeholder text.
- Collect no personal data. Children may play, so ask before opening any external link.
- Never commit signing keys, tokens or passwords. Set up `.gitignore` for this before the first commit. The repository may become public.
- Include app icons and launch screens for all platforms, made from the supplied ブイちゃん artwork on brand green.

## 12. Milestones

1. **Load and feel test.** Project setup, one sky, the cloud chart, ブイちゃん flapping and steering with the keyboard and touch, the reticle and one landing. Include the loading screen, font subsetting, LIFF startup and Azure deployment. Report the download size and the load time you measured. **Then stop.** I will test it inside LINE on real phones before you continue.
2. **Complete loop.** Stage 1 from title to stage clear, with lives, answers, the cut guide and saving.
3. **All stages.** Stages 2 to 4, wind, birds, trait and dish questions, and best and also-correct answers.
4. **Progression.** Levels, outfits, perks and the master screen.
5. **Polish.** Animation, reduced motion, sound support, English, wide screens, settings and accessibility.
6. **Release preparation.** Store builds, icons, LINE environments and a short release guide.

Commit at the end of each milestone with a summary of what changed, what you tested and what is still open.

## 13. Testing and definition of done

- Unit tests: hit testing for every cut (including points between cuts), scoring, level and stage unlocking, question selection, wing perks, and loading or upgrading saved progress.
- A data test that every question refers to real cuts, every cut has both languages, and both language files have the same keys.
- Visual checks of the main screens against the mockups at 360 x 640, 390 x 844 and 430 x 932, plus a desktop browser.
- `flutter analyze` is clean, and the web and Android builds succeed. iOS needs a Mac; if you are not on one, say clearly that it was not built.
- Steady 60 frames per second in the busiest scene (stage 4) on a mid-range phone.
- Buttons are at least 44 x 44, have labels for screen readers, and text meets 4.5:1 contrast.
- Never claim something works if you did not run it.

## 14. Still undecided: do not guess

List these in the README as open items:

- Final game title. 「とんで！ブイブイ」 is a working title.
- E-REX's approval of `cuts.json` and `questions.json`, which are marked as drafts.
- Product photo, product name, description and links.
- Audio files.
- Final app ID, LIFF IDs and Azure details.

Start by looking through the mockups and data. Then give me a short plan for milestone 1, including the packages you intend to use and why, and begin.
