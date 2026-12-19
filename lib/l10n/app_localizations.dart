import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ja'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ja, this message translates to:
  /// **'とんで！ブイブイ'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In ja, this message translates to:
  /// **'ぶた肉の部位をおぼえるゲーム'**
  String get tagline;

  /// No description provided for @start.
  ///
  /// In ja, this message translates to:
  /// **'はじめる'**
  String get start;

  /// No description provided for @closet.
  ///
  /// In ja, this message translates to:
  /// **'きせかえ'**
  String get closet;

  /// No description provided for @guide.
  ///
  /// In ja, this message translates to:
  /// **'ずかん'**
  String get guide;

  /// No description provided for @howToTitle.
  ///
  /// In ja, this message translates to:
  /// **'あそびかた'**
  String get howToTitle;

  /// No description provided for @howTo1Title.
  ///
  /// In ja, this message translates to:
  /// **'タップで はばたく'**
  String get howTo1Title;

  /// No description provided for @howTo1Body.
  ///
  /// In ja, this message translates to:
  /// **'画面をタップすると、ふわっと上へ。'**
  String get howTo1Body;

  /// No description provided for @howTo2Title.
  ///
  /// In ja, this message translates to:
  /// **'左右に うごかす'**
  String get howTo2Title;

  /// No description provided for @howTo2Body.
  ///
  /// In ja, this message translates to:
  /// **'指を左右にすべらせて、むきを変えよう。'**
  String get howTo2Body;

  /// No description provided for @howTo3Title.
  ///
  /// In ja, this message translates to:
  /// **'部位に とびこむ'**
  String get howTo3Title;

  /// No description provided for @howTo3Body.
  ///
  /// In ja, this message translates to:
  /// **'上の札に書かれた部位をめざそう。'**
  String get howTo3Body;

  /// No description provided for @whereIsCut.
  ///
  /// In ja, this message translates to:
  /// **'この部位はどこ？'**
  String get whereIsCut;

  /// No description provided for @whichCut.
  ///
  /// In ja, this message translates to:
  /// **'どの部位かな？'**
  String get whichCut;

  /// No description provided for @tapToFlap.
  ///
  /// In ja, this message translates to:
  /// **'タップではばたく'**
  String get tapToFlap;

  /// No description provided for @correct.
  ///
  /// In ja, this message translates to:
  /// **'せいかい！'**
  String get correct;

  /// No description provided for @best.
  ///
  /// In ja, this message translates to:
  /// **'ベスト！'**
  String get best;

  /// No description provided for @alsoCorrectTitle.
  ///
  /// In ja, this message translates to:
  /// **'それもあり！'**
  String get alsoCorrectTitle;

  /// No description provided for @addedToGuide.
  ///
  /// In ja, this message translates to:
  /// **'ずかんに登録したよ'**
  String get addedToGuide;

  /// No description provided for @recommended.
  ///
  /// In ja, this message translates to:
  /// **'おすすめ'**
  String get recommended;

  /// No description provided for @bestIs.
  ///
  /// In ja, this message translates to:
  /// **'ベストは「{cut}」'**
  String bestIs(String cut);

  /// No description provided for @alsoTasty.
  ///
  /// In ja, this message translates to:
  /// **'この部位でも、おいしい'**
  String get alsoTasty;

  /// No description provided for @nextCut.
  ///
  /// In ja, this message translates to:
  /// **'つぎの部位へ'**
  String get nextCut;

  /// No description provided for @nextQuestion.
  ///
  /// In ja, this message translates to:
  /// **'つぎの問題へ'**
  String get nextQuestion;

  /// No description provided for @close.
  ///
  /// In ja, this message translates to:
  /// **'おしい！'**
  String get close;

  /// No description provided for @thatWas.
  ///
  /// In ja, this message translates to:
  /// **'そこは「{cut}」だよ'**
  String thatWas(String cut);

  /// No description provided for @remaining.
  ///
  /// In ja, this message translates to:
  /// **'のこり'**
  String get remaining;

  /// No description provided for @flyAgain.
  ///
  /// In ja, this message translates to:
  /// **'もう一度とぶ'**
  String get flyAgain;

  /// No description provided for @missedChart.
  ///
  /// In ja, this message translates to:
  /// **'雲のはしっこ！もう一度'**
  String get missedChart;

  /// No description provided for @stages.
  ///
  /// In ja, this message translates to:
  /// **'ステージ'**
  String get stages;

  /// No description provided for @stageNumber.
  ///
  /// In ja, this message translates to:
  /// **'ステージ{n}'**
  String stageNumber(int n);

  /// No description provided for @stage1Sky.
  ///
  /// In ja, this message translates to:
  /// **'あさ'**
  String get stage1Sky;

  /// No description provided for @stage2Sky.
  ///
  /// In ja, this message translates to:
  /// **'夕やけ'**
  String get stage2Sky;

  /// No description provided for @stage3Sky.
  ///
  /// In ja, this message translates to:
  /// **'よぞら'**
  String get stage3Sky;

  /// No description provided for @stage4Sky.
  ///
  /// In ja, this message translates to:
  /// **'うちゅう'**
  String get stage4Sky;

  /// No description provided for @stage1Goal.
  ///
  /// In ja, this message translates to:
  /// **'名前をみて さがす'**
  String get stage1Goal;

  /// No description provided for @stage2Goal.
  ///
  /// In ja, this message translates to:
  /// **'図の名前が きえる'**
  String get stage2Goal;

  /// No description provided for @stage3Goal.
  ///
  /// In ja, this message translates to:
  /// **'とくちょうで 考える'**
  String get stage3Goal;

  /// No description provided for @stage4Goal.
  ///
  /// In ja, this message translates to:
  /// **'料理から 考える'**
  String get stage4Goal;

  /// No description provided for @youAreHere.
  ///
  /// In ja, this message translates to:
  /// **'いまここ'**
  String get youAreHere;

  /// No description provided for @wind.
  ///
  /// In ja, this message translates to:
  /// **'風'**
  String get wind;

  /// No description provided for @birds.
  ///
  /// In ja, this message translates to:
  /// **'鳥'**
  String get birds;

  /// No description provided for @windAndBirds.
  ///
  /// In ja, this message translates to:
  /// **'風と鳥'**
  String get windAndBirds;

  /// No description provided for @windHint.
  ///
  /// In ja, this message translates to:
  /// **'風と はんたいに うごこう'**
  String get windHint;

  /// No description provided for @birdHint.
  ///
  /// In ja, this message translates to:
  /// **'鳥がきたら、よけよう'**
  String get birdHint;

  /// No description provided for @bump.
  ///
  /// In ja, this message translates to:
  /// **'ごっつん！'**
  String get bump;

  /// No description provided for @bumpHint.
  ///
  /// In ja, this message translates to:
  /// **'少し落ちただけ。もう一度はばたこう'**
  String get bumpHint;

  /// No description provided for @levelUp.
  ///
  /// In ja, this message translates to:
  /// **'レベルアップ！'**
  String get levelUp;

  /// No description provided for @level.
  ///
  /// In ja, this message translates to:
  /// **'Lv.{n}'**
  String level(int n);

  /// No description provided for @newWings.
  ///
  /// In ja, this message translates to:
  /// **'あたらしい羽をゲット'**
  String get newWings;

  /// No description provided for @later.
  ///
  /// In ja, this message translates to:
  /// **'あとで'**
  String get later;

  /// No description provided for @wearAndFly.
  ///
  /// In ja, this message translates to:
  /// **'つけてとぶ'**
  String get wearAndFly;

  /// No description provided for @owned.
  ///
  /// In ja, this message translates to:
  /// **'もってるよ'**
  String get owned;

  /// No description provided for @wearing.
  ///
  /// In ja, this message translates to:
  /// **'つけてるよ'**
  String get wearing;

  /// No description provided for @unlockAt.
  ///
  /// In ja, this message translates to:
  /// **'Lv.{n}でゲット'**
  String unlockAt(int n);

  /// No description provided for @toNextLevel.
  ///
  /// In ja, this message translates to:
  /// **'あと{n}つ正解で Lv.{level}'**
  String toNextLevel(int n, int level);

  /// No description provided for @guideTitle.
  ///
  /// In ja, this message translates to:
  /// **'部位ずかん'**
  String get guideTitle;

  /// No description provided for @notFound.
  ///
  /// In ja, this message translates to:
  /// **'まだ見つけていない'**
  String get notFound;

  /// No description provided for @collectAll.
  ///
  /// In ja, this message translates to:
  /// **'ぜんぶ集めて、部位マスターになろう'**
  String get collectAll;

  /// No description provided for @master.
  ///
  /// In ja, this message translates to:
  /// **'部位マスター！'**
  String get master;

  /// No description provided for @masterLine.
  ///
  /// In ja, this message translates to:
  /// **'おぼえた部位を、\n食卓で。'**
  String get masterLine;

  /// No description provided for @playAgain.
  ///
  /// In ja, this message translates to:
  /// **'もう一度あそぶ'**
  String get playAgain;

  /// No description provided for @paused.
  ///
  /// In ja, this message translates to:
  /// **'ひとやすみ'**
  String get paused;

  /// No description provided for @resume.
  ///
  /// In ja, this message translates to:
  /// **'つづける'**
  String get resume;

  /// No description provided for @quitStage.
  ///
  /// In ja, this message translates to:
  /// **'ステージをやめる'**
  String get quitStage;

  /// No description provided for @stageFailed.
  ///
  /// In ja, this message translates to:
  /// **'もうひといき！'**
  String get stageFailed;

  /// No description provided for @retryStage.
  ///
  /// In ja, this message translates to:
  /// **'もう一度ちょうせん'**
  String get retryStage;

  /// No description provided for @stageClear.
  ///
  /// In ja, this message translates to:
  /// **'ステージクリア！'**
  String get stageClear;

  /// No description provided for @settings.
  ///
  /// In ja, this message translates to:
  /// **'せってい'**
  String get settings;

  /// No description provided for @sound.
  ///
  /// In ja, this message translates to:
  /// **'おと'**
  String get sound;

  /// No description provided for @language.
  ///
  /// In ja, this message translates to:
  /// **'ことば'**
  String get language;

  /// No description provided for @credits.
  ///
  /// In ja, this message translates to:
  /// **'クレジット'**
  String get credits;

  /// No description provided for @back.
  ///
  /// In ja, this message translates to:
  /// **'もどる'**
  String get back;

  /// No description provided for @shareResult.
  ///
  /// In ja, this message translates to:
  /// **'LINEでシェア'**
  String get shareResult;

  /// No description provided for @share.
  ///
  /// In ja, this message translates to:
  /// **'シェア'**
  String get share;

  /// No description provided for @loading.
  ///
  /// In ja, this message translates to:
  /// **'よみこみ中…'**
  String get loading;

  /// Button after the last answer of a stage, before stage clear or stage failed.
  ///
  /// In ja, this message translates to:
  /// **'つぎへ'**
  String get next;

  /// Counter: cuts found in the guide, or the question number in a stage.
  ///
  /// In ja, this message translates to:
  /// **'{found}/{total}'**
  String foundCount(int found, int total);

  /// No description provided for @on.
  ///
  /// In ja, this message translates to:
  /// **'オン'**
  String get on;

  /// No description provided for @off.
  ///
  /// In ja, this message translates to:
  /// **'オフ'**
  String get off;

  /// Name of Japanese, always written in Japanese.
  ///
  /// In ja, this message translates to:
  /// **'日本語'**
  String get languageJa;

  /// Name of English, always written in English.
  ///
  /// In ja, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @creditsFonts.
  ///
  /// In ja, this message translates to:
  /// **'フォント：Mochiy Pop One、Zen Maru Gothic（SIL Open Font License 1.1）'**
  String get creditsFonts;

  /// No description provided for @creditsEngine.
  ///
  /// In ja, this message translates to:
  /// **'Flutter と Flame で作りました。'**
  String get creditsEngine;

  /// No description provided for @licenses.
  ///
  /// In ja, this message translates to:
  /// **'ライセンス'**
  String get licenses;

  /// Under the sound switch while the game has no audio files yet.
  ///
  /// In ja, this message translates to:
  /// **'おとは じゅんびちゅう'**
  String get soundSoon;

  /// No description provided for @obstaclesTitle.
  ///
  /// In ja, this message translates to:
  /// **'空の おじゃまもの'**
  String get obstaclesTitle;

  /// No description provided for @windBody.
  ///
  /// In ja, this message translates to:
  /// **'ふくと、横に ながされる。\nはんたいに うごいて もどろう。'**
  String get windBody;

  /// No description provided for @birdName.
  ///
  /// In ja, this message translates to:
  /// **'鳥（シマエナガ）'**
  String get birdName;

  /// No description provided for @birdBody.
  ///
  /// In ja, this message translates to:
  /// **'ぶつかると、少し落ちる。\nライフは へらないよ。'**
  String get birdBody;

  /// No description provided for @noObstacles.
  ///
  /// In ja, this message translates to:
  /// **'なし'**
  String get noObstacles;

  /// No description provided for @helpsBirds.
  ///
  /// In ja, this message translates to:
  /// **'鳥を よけやすい'**
  String get helpsBirds;

  /// No description provided for @helpsWind.
  ///
  /// In ja, this message translates to:
  /// **'風に ながされにくい'**
  String get helpsWind;

  /// No description provided for @perfectFor.
  ///
  /// In ja, this message translates to:
  /// **'{dish}にぴったり'**
  String perfectFor(String dish);

  /// No description provided for @cutIntro.
  ///
  /// In ja, this message translates to:
  /// **'{cut}は、'**
  String cutIntro(String cut);

  /// No description provided for @unknownCut.
  ///
  /// In ja, this message translates to:
  /// **'？？？'**
  String get unknownCut;

  /// No description provided for @growthTitle.
  ///
  /// In ja, this message translates to:
  /// **'ブイちゃんの成長'**
  String get growthTitle;

  /// No description provided for @a11yPause.
  ///
  /// In ja, this message translates to:
  /// **'一時停止'**
  String get a11yPause;

  /// No description provided for @a11yWarning.
  ///
  /// In ja, this message translates to:
  /// **'ちゅうい'**
  String get a11yWarning;

  /// No description provided for @a11yLivesLeft.
  ///
  /// In ja, this message translates to:
  /// **'のこり{n}回'**
  String a11yLivesLeft(int n);

  /// No description provided for @a11yLevelProgress.
  ///
  /// In ja, this message translates to:
  /// **'つぎのレベルまで{percent}パーセント'**
  String a11yLevelProgress(int percent);

  /// No description provided for @a11yChart.
  ///
  /// In ja, this message translates to:
  /// **'ぶたの形をした部位図の雲'**
  String get a11yChart;

  /// No description provided for @a11yDrawing.
  ///
  /// In ja, this message translates to:
  /// **'オーナーのお嬢さまが描いたブイちゃんの原画'**
  String get a11yDrawing;

  /// No description provided for @a11yLocked.
  ///
  /// In ja, this message translates to:
  /// **'まだ つかえない'**
  String get a11yLocked;

  /// No description provided for @originTitle.
  ///
  /// In ja, this message translates to:
  /// **'ブイちゃんは、この絵から'**
  String get originTitle;

  /// No description provided for @originLink.
  ///
  /// In ja, this message translates to:
  /// **'ブイちゃんの原画'**
  String get originLink;

  /// No description provided for @originCredit.
  ///
  /// In ja, this message translates to:
  /// **'原画：オーナーのお嬢さま'**
  String get originCredit;

  /// No description provided for @originFeature1.
  ///
  /// In ja, this message translates to:
  /// **'まるい めがね'**
  String get originFeature1;

  /// No description provided for @originFeature2.
  ///
  /// In ja, this message translates to:
  /// **'大きな たれ耳'**
  String get originFeature2;

  /// No description provided for @originFeature3.
  ///
  /// In ja, this message translates to:
  /// **'ほっぺの線'**
  String get originFeature3;

  /// No description provided for @originFeature4.
  ///
  /// In ja, this message translates to:
  /// **'E-REXのTシャツ'**
  String get originFeature4;

  /// No description provided for @originFeature5.
  ///
  /// In ja, this message translates to:
  /// **'ギザギザの ひづめ'**
  String get originFeature5;

  /// No description provided for @furiganaSetting.
  ///
  /// In ja, this message translates to:
  /// **'ふりがな'**
  String get furiganaSetting;

  /// Link to E-REX's website, e-rex.jp. Draft text.
  ///
  /// In ja, this message translates to:
  /// **'E-REXのサイトへ'**
  String get erexSite;

  /// No description provided for @privacyPolicy.
  ///
  /// In ja, this message translates to:
  /// **'プライバシーポリシー'**
  String get privacyPolicy;

  /// No description provided for @leaveTitle.
  ///
  /// In ja, this message translates to:
  /// **'ゲームの そとへ でるよ'**
  String get leaveTitle;

  /// Asked before leaving the game for a web page. Draft text.
  ///
  /// In ja, this message translates to:
  /// **'おうちのひとと いっしょに みてね。'**
  String get leaveBody;

  /// No description provided for @leaveOpen.
  ///
  /// In ja, this message translates to:
  /// **'ひらく'**
  String get leaveOpen;

  /// No description provided for @leaveCancel.
  ///
  /// In ja, this message translates to:
  /// **'やめる'**
  String get leaveCancel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
