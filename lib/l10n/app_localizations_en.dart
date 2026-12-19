// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Tonde! BuiBui';

  @override
  String get tagline => 'Learn your pork cuts';

  @override
  String get start => 'Play';

  @override
  String get closet => 'Outfits';

  @override
  String get guide => 'Cut guide';

  @override
  String get howToTitle => 'How to play';

  @override
  String get howTo1Title => 'Tap to flap';

  @override
  String get howTo1Body => 'Tap the screen to float upwards.';

  @override
  String get howTo2Title => 'Slide to steer';

  @override
  String get howTo2Body => 'Slide your finger left or right to turn.';

  @override
  String get howTo3Title => 'Fly into the cut';

  @override
  String get howTo3Body => 'Aim for the cut on the sign.';

  @override
  String get whereIsCut => 'Where is this cut?';

  @override
  String get whichCut => 'Which cut is it?';

  @override
  String get tapToFlap => 'Tap to flap';

  @override
  String get correct => 'Correct!';

  @override
  String get best => 'Best!';

  @override
  String get alsoCorrectTitle => 'Good pick!';

  @override
  String get addedToGuide => 'Added to your cut guide';

  @override
  String get recommended => 'Try it as';

  @override
  String bestIs(String cut) {
    return 'The best is $cut';
  }

  @override
  String get alsoTasty => 'These work too';

  @override
  String get nextCut => 'Next cut';

  @override
  String get nextQuestion => 'Next question';

  @override
  String get close => 'So close!';

  @override
  String thatWas(String cut) {
    return 'That was $cut';
  }

  @override
  String get remaining => 'Left';

  @override
  String get flyAgain => 'Fly again';

  @override
  String get missedChart => 'Missed the chart! Try again';

  @override
  String get stages => 'Stages';

  @override
  String stageNumber(int n) {
    return 'Stage $n';
  }

  @override
  String get stage1Sky => 'Morning';

  @override
  String get stage2Sky => 'Sunset';

  @override
  String get stage3Sky => 'Night';

  @override
  String get stage4Sky => 'Space';

  @override
  String get stage1Goal => 'Find it by name';

  @override
  String get stage2Goal => 'The labels vanish';

  @override
  String get stage3Goal => 'Think about traits';

  @override
  String get stage4Goal => 'Think about dishes';

  @override
  String get youAreHere => 'You are here';

  @override
  String get wind => 'Wind';

  @override
  String get birds => 'Birds';

  @override
  String get windAndBirds => 'Wind and birds';

  @override
  String get windHint => 'Steer against the wind';

  @override
  String get birdHint => 'Dodge the birds';

  @override
  String get bump => 'Bonk!';

  @override
  String get bumpHint => 'Just a little drop. Flap again!';

  @override
  String get levelUp => 'Level up!';

  @override
  String level(int n) {
    return 'Lv.$n';
  }

  @override
  String get newWings => 'New wings!';

  @override
  String get later => 'Later';

  @override
  String get wearAndFly => 'Wear and fly';

  @override
  String get owned => 'Owned';

  @override
  String get wearing => 'Wearing';

  @override
  String unlockAt(int n) {
    return 'Unlocks at Lv.$n';
  }

  @override
  String toNextLevel(int n, int level) {
    return '$n more to reach Lv.$level';
  }

  @override
  String get guideTitle => 'Cut guide';

  @override
  String get notFound => 'Not found yet';

  @override
  String get collectAll => 'Collect them all to become a cut master';

  @override
  String get master => 'Cut master!';

  @override
  String get masterLine => 'The cuts you learned,\non your table.';

  @override
  String get playAgain => 'Play again';

  @override
  String get paused => 'Paused';

  @override
  String get resume => 'Resume';

  @override
  String get quitStage => 'Leave stage';

  @override
  String get stageFailed => 'Nearly there!';

  @override
  String get retryStage => 'Try again';

  @override
  String get stageClear => 'Stage clear!';

  @override
  String get settings => 'Settings';

  @override
  String get sound => 'Sound';

  @override
  String get language => 'Language';

  @override
  String get credits => 'Credits';

  @override
  String get back => 'Back';

  @override
  String get shareResult => 'Share on LINE';

  @override
  String get share => 'Share';

  @override
  String get loading => 'Loading…';

  @override
  String get next => 'Next';

  @override
  String foundCount(int found, int total) {
    return '$found/$total';
  }

  @override
  String get on => 'On';

  @override
  String get off => 'Off';

  @override
  String get languageJa => '日本語';

  @override
  String get languageEn => 'English';

  @override
  String get creditsFonts =>
      'Fonts: Mochiy Pop One, Zen Maru Gothic (SIL Open Font License 1.1)';

  @override
  String get creditsEngine => 'Made with Flutter and Flame.';

  @override
  String get licenses => 'Licences';

  @override
  String get soundSoon => 'Sounds are on their way';

  @override
  String get obstaclesTitle => 'Trouble in the sky';

  @override
  String get windBody =>
      'It pushes you sideways.\nSteer the other way to get back.';

  @override
  String get birdName => 'Birds (long-tailed tits)';

  @override
  String get birdBody =>
      'A bump makes you drop a little.\nYou won\'t lose a life.';

  @override
  String get noObstacles => 'None';

  @override
  String get helpsBirds => 'Easier to dodge birds';

  @override
  String get helpsWind => 'Harder to blow away';

  @override
  String perfectFor(String dish) {
    return 'Perfect for $dish';
  }

  @override
  String cutIntro(String cut) {
    return '$cut: ';
  }

  @override
  String get unknownCut => '???';

  @override
  String get growthTitle => 'How Bui-chan grows';

  @override
  String get a11yPause => 'Pause';

  @override
  String get a11yWarning => 'Warning';

  @override
  String a11yLivesLeft(int n) {
    return '$n lives left';
  }

  @override
  String a11yLevelProgress(int percent) {
    return '$percent percent to the next level';
  }

  @override
  String get a11yChart => 'Pig-shaped cloud showing the cuts';

  @override
  String get a11yDrawing =>
      'The original Bui-chan drawing by the owner\'s daughter';

  @override
  String get a11yLocked => 'Locked';

  @override
  String get originTitle => 'It all began with this drawing';

  @override
  String get originLink => 'Bui-chan\'s original drawing';

  @override
  String get originCredit => 'Original drawing by the owner\'s daughter';

  @override
  String get originFeature1 => 'Round glasses';

  @override
  String get originFeature2 => 'Big floppy ears';

  @override
  String get originFeature3 => 'Cheek marks';

  @override
  String get originFeature4 => 'E-REX T-shirt';

  @override
  String get originFeature5 => 'Zigzag hooves';

  @override
  String get furiganaSetting => 'Furigana';

  @override
  String get erexSite => 'Visit e-rex.jp';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get leaveTitle => 'You\'re leaving the game';

  @override
  String get leaveBody => 'Ask a grown-up before you go.';

  @override
  String get leaveOpen => 'Open';

  @override
  String get leaveCancel => 'Cancel';
}
