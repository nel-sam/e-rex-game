// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'とんで！ブイブイ';

  @override
  String get tagline => 'ぶた肉の部位をおぼえるゲーム';

  @override
  String get start => 'はじめる';

  @override
  String get closet => 'きせかえ';

  @override
  String get guide => 'ずかん';

  @override
  String get howToTitle => 'あそびかた';

  @override
  String get howTo1Title => 'タップで はばたく';

  @override
  String get howTo1Body => '画面をタップすると、ふわっと上へ。';

  @override
  String get howTo2Title => '左右に うごかす';

  @override
  String get howTo2Body => '指を左右にすべらせて、むきを変えよう。';

  @override
  String get howTo3Title => '部位に とびこむ';

  @override
  String get howTo3Body => '上の札に書かれた部位をめざそう。';

  @override
  String get whereIsCut => 'この部位はどこ？';

  @override
  String get whichCut => 'どの部位かな？';

  @override
  String get tapToFlap => 'タップではばたく';

  @override
  String get correct => 'せいかい！';

  @override
  String get best => 'ベスト！';

  @override
  String get alsoCorrectTitle => 'それもあり！';

  @override
  String get addedToGuide => 'ずかんに登録したよ';

  @override
  String get recommended => 'おすすめ';

  @override
  String bestIs(String cut) {
    return 'ベストは「$cut」';
  }

  @override
  String get alsoTasty => 'この部位でも、おいしい';

  @override
  String get nextCut => 'つぎの部位へ';

  @override
  String get nextQuestion => 'つぎの問題へ';

  @override
  String get close => 'おしい！';

  @override
  String thatWas(String cut) {
    return 'そこは「$cut」だよ';
  }

  @override
  String get remaining => 'のこり';

  @override
  String get flyAgain => 'もう一度とぶ';

  @override
  String get missedChart => '雲のはしっこ！もう一度';

  @override
  String get stages => 'ステージ';

  @override
  String stageNumber(int n) {
    return 'ステージ$n';
  }

  @override
  String get stage1Sky => 'あさ';

  @override
  String get stage2Sky => '夕やけ';

  @override
  String get stage3Sky => 'よぞら';

  @override
  String get stage4Sky => 'うちゅう';

  @override
  String get stage1Goal => '名前をみて さがす';

  @override
  String get stage2Goal => '図の名前が きえる';

  @override
  String get stage3Goal => 'とくちょうで 考える';

  @override
  String get stage4Goal => '料理から 考える';

  @override
  String get youAreHere => 'いまここ';

  @override
  String get wind => '風';

  @override
  String get birds => '鳥';

  @override
  String get windAndBirds => '風と鳥';

  @override
  String get windHint => '風と はんたいに うごこう';

  @override
  String get birdHint => '鳥がきたら、よけよう';

  @override
  String get bump => 'ごっつん！';

  @override
  String get bumpHint => '少し落ちただけ。もう一度はばたこう';

  @override
  String get levelUp => 'レベルアップ！';

  @override
  String level(int n) {
    return 'Lv.$n';
  }

  @override
  String get newWings => 'あたらしい羽をゲット';

  @override
  String get later => 'あとで';

  @override
  String get wearAndFly => 'つけてとぶ';

  @override
  String get owned => 'もってるよ';

  @override
  String get wearing => 'つけてるよ';

  @override
  String unlockAt(int n) {
    return 'Lv.$nでゲット';
  }

  @override
  String toNextLevel(int n, int level) {
    return 'あと$nつ正解で Lv.$level';
  }

  @override
  String get guideTitle => '部位ずかん';

  @override
  String get notFound => 'まだ見つけていない';

  @override
  String get collectAll => 'ぜんぶ集めて、部位マスターになろう';

  @override
  String get master => '部位マスター！';

  @override
  String get masterLine => 'おぼえた部位を、\n食卓で。';

  @override
  String get playAgain => 'もう一度あそぶ';

  @override
  String get paused => 'ひとやすみ';

  @override
  String get resume => 'つづける';

  @override
  String get quitStage => 'ステージをやめる';

  @override
  String get stageFailed => 'もうひといき！';

  @override
  String get retryStage => 'もう一度ちょうせん';

  @override
  String get stageClear => 'ステージクリア！';

  @override
  String get settings => 'せってい';

  @override
  String get sound => 'おと';

  @override
  String get language => 'ことば';

  @override
  String get credits => 'クレジット';

  @override
  String get back => 'もどる';

  @override
  String get shareResult => 'LINEでシェア';

  @override
  String get share => 'シェア';

  @override
  String get loading => 'よみこみ中…';

  @override
  String get next => 'つぎへ';

  @override
  String foundCount(int found, int total) {
    return '$found/$total';
  }

  @override
  String get on => 'オン';

  @override
  String get off => 'オフ';

  @override
  String get languageJa => '日本語';

  @override
  String get languageEn => 'English';

  @override
  String get creditsFonts =>
      'フォント：Mochiy Pop One、Zen Maru Gothic（SIL Open Font License 1.1）';

  @override
  String get creditsEngine => 'Flutter と Flame で作りました。';

  @override
  String get licenses => 'ライセンス';

  @override
  String get soundSoon => 'おとは じゅんびちゅう';

  @override
  String get obstaclesTitle => '空の おじゃまもの';

  @override
  String get windBody => 'ふくと、横に ながされる。\nはんたいに うごいて もどろう。';

  @override
  String get birdName => '鳥（シマエナガ）';

  @override
  String get birdBody => 'ぶつかると、少し落ちる。\nライフは へらないよ。';

  @override
  String get noObstacles => 'なし';

  @override
  String get helpsBirds => '鳥を よけやすい';

  @override
  String get helpsWind => '風に ながされにくい';

  @override
  String perfectFor(String dish) {
    return '$dishにぴったり';
  }

  @override
  String cutIntro(String cut) {
    return '$cutは、';
  }

  @override
  String get unknownCut => '？？？';

  @override
  String get growthTitle => 'ブイちゃんの成長';

  @override
  String get a11yPause => '一時停止';

  @override
  String get a11yWarning => 'ちゅうい';

  @override
  String a11yLivesLeft(int n) {
    return 'のこり$n回';
  }

  @override
  String a11yLevelProgress(int percent) {
    return 'つぎのレベルまで$percentパーセント';
  }

  @override
  String get a11yChart => 'ぶたの形をした部位図の雲';

  @override
  String get a11yDrawing => 'オーナーのお嬢さまが描いたブイちゃんの原画';

  @override
  String get a11yLocked => 'まだ つかえない';

  @override
  String get originTitle => 'ブイちゃんは、この絵から';

  @override
  String get originLink => 'ブイちゃんの原画';

  @override
  String get originCredit => '原画：オーナーのお嬢さま';

  @override
  String get originFeature1 => 'まるい めがね';

  @override
  String get originFeature2 => '大きな たれ耳';

  @override
  String get originFeature3 => 'ほっぺの線';

  @override
  String get originFeature4 => 'E-REXのTシャツ';

  @override
  String get originFeature5 => 'ギザギザの ひづめ';

  @override
  String get furiganaSetting => 'ふりがな';

  @override
  String get erexSite => 'E-REXのサイトへ';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get leaveTitle => 'ゲームの そとへ でるよ';

  @override
  String get leaveBody => 'おうちのひとと いっしょに みてね。';

  @override
  String get leaveOpen => 'ひらく';

  @override
  String get leaveCancel => 'やめる';
}
