import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'strings_de.dart';
import 'strings_es.dart';
import 'strings_fr.dart';
import 'strings_tr.dart';

/// All user-facing strings, in English and Arabic. One abstract contract so
/// every string is easy to find and audit; nothing is hardcoded in widgets.
abstract class Strings {
  String get appName;

  // Onboarding
  String get welcomeTitle;
  String get welcomeBody;
  String get mixTitle;
  String get mixBody;
  String get timerTitle;
  String get timerBody;
  String get offlineTitle;
  String get offlineBody;
  String get getStarted;
  String get next;
  String get skip;

  // Navigation
  String get navSounds;
  String get navMixes;
  String get navSettings;

  // Sounds page
  String get soundsTitle;
  String get searchHint;
  String get tapToPlay;
  String get preparing;
  String get catAll;
  String get catNoise;
  String get catWater;
  String get catNature;
  String get catHome;
  String get catTravel;
  String get catBaby;
  String get babyVolumeNote;

  // Sound names
  String get soundWhiteNoise;
  String get soundPinkNoise;
  String get soundBrownNoise;
  String get soundRain;
  String get soundHeavyRain;
  String get soundThunderstorm;
  String get soundOcean;
  String get soundStream;
  String get soundWaterfall;
  String get soundWind;
  String get soundCrickets;
  String get soundFireplace;
  String get soundBees;
  String get soundCatPurr;
  String get soundDawnBirds;
  String get soundForestMorning;
  String get soundFrogsPond;
  String get soundHelicopter;
  String get soundLibrary;
  String get soundLoons;
  String get soundOwlNight;
  String get soundRainTent;
  String get soundRiverFlow;
  String get soundSeaWavesRocks;
  String get soundSeagulls;
  String get soundTibetanBowl;
  String get soundWhale;
  String get soundWindTrees;
  String get soundFan;
  String get soundAirConditioner;
  String get soundHairDryer;
  String get soundAirplane;
  String get soundCarRide;
  String get bedtimeReminder;
  String get reminderOff;
  String get reminderTitle;
  String get reminderBody;
  String get reminderDenied;
  String get soundGreenNoise;
  String get soundRainLeaves;
  String get soundDistantThunder;
  String get soundBrook;
  String get soundWindChimes;
  String get soundTrain;
  String get soundWashingMachine;
  String get soundHeartbeat;
  String get soundBabyShush;
  String get soundBabyWomb;
  String get soundBabyPink;
  String get soundBabyFan;
  String get catFavorites;
  String get nightClock;
  String get customTimer;
  String get noFavorites;
  String get noFavoritesTitle;
  String get noSearchResults;
  String get soundLoadError;
  String get tapToExit;

  // Player / mixer
  String get nowPlaying;
  String get mixer;
  String get pause;
  String get play;
  String get stopAll;
  String get saveMix;
  String get mixSaved;
  String get nameYourMix;
  String get save;
  String get cancel;
  String get sleepTimer;
  String get timerOff;
  String timerMinutes(int m);
  String timerHours(int h);
  String get fadeOutNote;
  String timerEndsAt(String time);

  // Mixes page
  String get mixesTitle;
  String get yourMixes;
  String get curatedMixes;
  String get noMixesYet;
  String get noMixesHint;
  String get deleteMix;
  String get rewardedTitle;
  String get rewardedBody;
  String get rewardedButton;
  String get rewardedDone;
  String get rewardedFailed;
  String get rewardedActive;
  String get editLabel;
  String get removeLabel;
  String deleteMixConfirm(String name);
  String mixSoundsCount(int n);

  // Settings
  String get settingsTitle;
  String get generalSection;
  String get languageLabel;
  String get themeLabel;
  String get themeSystem;
  String get themeLight;
  String get themeDark;
  String get timerSection;
  String get fadeDuration;
  String get fadeShort;
  String get fadeMedium;
  String get fadeLong;
  String get keepPlayingNote;
  String get aboutSection;
  String get shareApp;
  String get shareText;
  String get shareSubject;
  String get rateApp;
  String get feedback;
  String get feedbackSubject;
  String get privacyPolicy;
  String get adPrivacyOptions;
  String get termsOfUse;
  String get ourApps;
  String get aboutApp;
  String get version;
  String get aboutBody;
  String get soundCredits;
  String get soundDrizzle;
  String get soundMonsoonRain;
  String get soundPorchRain;
  String get soundRainGutter;
  String get soundRollingThunder;
  String get soundApproachingStorm;
  String get soundHeavyStorm;
  String get soundGentleSurf;
  String get soundDeepSwell;
  String get soundStormySea;
  String get soundBabblingCreek;
  String get soundSlowRiver;
  String get soundFountain;
  String get soundBreeze;
  String get soundStormWind;
  String get soundCanyonWind;
  String get soundWinterWind;
  String get soundCracklingFire;
  String get soundEmbers;
  String get soundDeskFan;
  String get soundCeilingFan;
  String get soundExhaustFan;
  String get soundRainAndThunder;
  String get soundWindAndRain;
  String get soundOceanWind;
  String get soundFireCrickets;
  String get soundRainCrickets;
  String get soundStreamWind;
  String get soundThunderOcean;
  String get soundChimesBreeze;
  String get soundWaterfallRain;
  String get soundNightForest;
  String get soundRainFan;
  String get soundTrainRain;
  String get soundShushRain;
  String get soundHeartbeatShush;
  String get soundBrownRain;
  String get soundPinkOcean;
  String get soundAirplaneRain;
  String get soundCarRain;
  String get soundWhiteFan;
  String get soundBrownWind;
  String get soundPinkRain;
  String get soundFireWind;
  String get soundStreamCrickets;
  String get soundChimesRain;
  String get soundCaveWind;
  String get resetApp;
  String get resetConfirm;
  String get reset;
  String get pressBackAgainToExit;

  // Goal, Pro and paywall
  String get goalTitle;
  String get goalBody;
  String get goalFallAsleep;
  String get goalStayAsleep;
  String get goalBlockNoise;
  String get goalBaby;
  String get goalFocus;
  String get pickedForYou;
  String get layerSounds;
  String get proBadge;
  String get goPro;
  String curatedMixName(String id);
  String get proName;
  String get proTagline;
  String get proBenefitSounds;
  String get proBenefitMixer;
  String get notifChannelBedtime;
  String get notifChannelBedtimeDesc;
  String get notifChannelTrial;
  String get notifChannelTrialDesc;
  String get notifChannelWake;
  String get notifChannelWakeDesc;
  String get proBenefitTimer;
  String get proBenefitAds;
  String get planWeekly;
  String get planMonthly;
  String get planYearly;
  String get planLifetime;
  String get bestValue;
  String get oneTimePayment;
  String perWeekLabel(String p);
  String perMonthLabel(String p);
  String perYearLabel(String p);
  String equivWeek(String p);
  String saveBadge(int n);
  String trialLine(int n, String p);
  String get trialReminder;
  String ctaTrial(int n);
  String get ctaContinue;
  String get ctaUnlock;
  String get restorePurchases;
  String get restoredOk;
  String get restoreNone;
  String get purchaseFailed;
  String get offersUnavailable;
  String get tryAgain;
  String get closeLabel;
  String get autoRenewNote;
  String get soundTinRoofRain;
  String get soundWindowRain;
  String get soundSoftSurf;
  String get soundMountainRiver;
  String get soundSnowWind;
  String get soundCampfire;
  String get soundSpaceHum;
  String get soundShower;
  String get soundUnderwater;
  String get soundCaveDrips;

  String get statsTitle;
  String get statsWeek;
  String get statsNights;
  String get statsAvg;
  String get statsEmpty;
  String get statsLocal;
  String statsDuration(int minutes);
  String get routinesHeader;
  String routineName(String id);
  String routineSub(int m);
  String get routineReminderTip;
  String get alarmLabel;
  String get alarmSub;
  String get alarmTitle;
  String get alarmBody;
  String welcomeRenewLine(String price);
  String get reasonSound;
  String get reasonMixer;
  String get reasonTimer;
  String get reasonSession;
  String get offerTitle;
  String offerBody(int n);
  String get offerCta;
  String get offerDismiss;
  String get proActiveTitle;
  String get proActiveBody;
  String get manageSubscription;
  String get trialReminderTitle;
  String get trialReminderBody;
}

class EnStrings extends Strings {
  @override
  String get appName => 'Sleep Sounds: White Noise';

  @override
  String get welcomeTitle => 'Fall asleep faster';
  @override
  String get welcomeBody =>
      'Calming rain, ocean waves, white noise and more, generated right on your phone.';
  @override
  String get mixTitle => 'Mix your perfect sound';
  @override
  String get mixBody =>
      'Layer sounds and tune each volume: rain on the ocean, thunder over brown noise. Save your mixes.';
  @override
  String get timerTitle => 'Sleep timer with fade-out';
  @override
  String get timerBody =>
      'Drift off while the sound gently fades away. No sudden silence.';
  @override
  String get offlineTitle => 'Works fully offline';
  @override
  String get offlineBody =>
      'Every sound is synthesized on your device. No streaming and no account needed.';
  @override
  String get getStarted => 'Get started';
  @override
  String get next => 'Next';
  @override
  String get skip => 'Skip';

  @override
  String get navSounds => 'Sounds';
  @override
  String get navMixes => 'Mixes';
  @override
  String get navSettings => 'Settings';

  @override
  String get soundsTitle => 'Sounds';
  @override
  String get searchHint => 'Search sounds';
  @override
  String get tapToPlay => 'Tap to play';
  @override
  String get preparing => 'Preparing...';
  @override
  String get catAll => 'All';
  @override
  String get catNoise => 'Noise';
  @override
  String get catWater => 'Water';
  @override
  String get catNature => 'Nature';
  @override
  String get catHome => 'Home';
  @override
  String get catTravel => 'Travel';
  @override
  String get catBaby => 'Baby';
  @override
  String get babyVolumeNote =>
      'For babies: keep the volume low and the phone well away from the crib. The American Academy of Pediatrics\' parenting site (healthychildren.org) warns that loud noise can harm children\'s hearing.';

  @override
  String get soundWhiteNoise => 'White Noise';
  @override
  String get soundPinkNoise => 'Pink Noise';
  @override
  String get soundBrownNoise => 'Brown Noise';
  @override
  String get soundRain => 'Rain';
  @override
  String get soundHeavyRain => 'Heavy Rain';
  @override
  String get soundThunderstorm => 'Thunderstorm';
  @override
  String get soundOcean => 'Ocean Waves';
  @override
  String get soundStream => 'River Stream';
  @override
  String get soundWaterfall => 'Waterfall';
  @override
  String get soundWind => 'Wind';
  @override
  String get soundCrickets => 'Night Crickets';
  @override
  String get soundFireplace => 'Fireplace';
  @override
  String get soundBees => 'Bees';
  @override
  String get soundCatPurr => 'Cat purring';
  @override
  String get soundDawnBirds => 'Dawn birds';
  @override
  String get soundForestMorning => 'Forest morning';
  @override
  String get soundFrogsPond => 'Pond frogs';
  @override
  String get soundHelicopter => 'Helicopter';
  @override
  String get soundLibrary => 'Library';
  @override
  String get soundLoons => 'Loons';
  @override
  String get soundOwlNight => 'Night owl';
  @override
  String get soundRainTent => 'Rain on tent';
  @override
  String get soundRiverFlow => 'River flow';
  @override
  String get soundSeaWavesRocks => 'Waves on rocks';
  @override
  String get soundSeagulls => 'Seagulls';
  @override
  String get soundTibetanBowl => 'Tibetan bowl';
  @override
  String get soundWhale => 'Whale song';
  @override
  String get soundWindTrees => 'Wind in trees';
  @override
  String get soundFan => 'Fan';
  @override
  String get soundAirConditioner => 'Air Conditioner';
  @override
  String get soundHairDryer => 'Hair Dryer';
  @override
  String get soundAirplane => 'Airplane Cabin';
  @override
  String get soundCarRide => 'Car Ride';
  @override
  String get bedtimeReminder => 'Bedtime reminder';
  @override
  String get reminderOff => 'Off';
  @override
  String get reminderTitle => 'Time to wind down';
  @override
  String get reminderBody => 'Start your sleep sounds and drift off.';
  @override
  String get reminderDenied =>
      'Notifications are off. Allow them in system settings to get reminders.';
  @override
  String get soundGreenNoise => 'Green Noise';
  @override
  String get soundRainLeaves => 'Rain on Leaves';
  @override
  String get soundDistantThunder => 'Distant Thunder';
  @override
  String get soundBrook => 'Bubbling Brook';
  @override
  String get soundWindChimes => 'Wind Chimes';
  @override
  String get soundTrain => 'Night Train';
  @override
  String get soundWashingMachine => 'Washing Machine';
  @override
  String get soundHeartbeat => 'Heartbeat';
  @override
  String get soundBabyShush => 'Shushing';
  @override
  String get soundBabyWomb => 'Womb heartbeat';
  @override
  String get soundBabyPink => 'Soft pink noise';
  @override
  String get soundBabyFan => 'Gentle fan';
  @override
  String get catFavorites => 'Favorites';
  @override
  String get nightClock => 'Night clock';
  @override
  String get customTimer => 'Custom';
  @override
  String get noFavorites => 'Long-press a sound to add it to Favorites.';
  @override
  String get noFavoritesTitle => 'No favorite sounds yet';
  @override
  String get noSearchResults => 'No sounds match your search';
  @override
  String get soundLoadError =>
      'This sound could not be prepared. Please try again.';
  @override
  String get tapToExit => 'Tap to exit';

  @override
  String get nowPlaying => 'Now playing';
  @override
  String get mixer => 'Mixer';
  @override
  String get pause => 'Pause';
  @override
  String get play => 'Play';
  @override
  String get stopAll => 'Stop all';
  @override
  String get saveMix => 'Save mix';
  @override
  String get mixSaved => 'Mix saved';
  @override
  String get nameYourMix => 'Name your mix';
  @override
  String get save => 'Save';
  @override
  String get cancel => 'Cancel';
  @override
  String get sleepTimer => 'Sleep timer';
  @override
  String get timerOff => 'Off';
  @override
  String timerMinutes(int m) => '$m min';
  @override
  String timerHours(int h) => '$h h';
  @override
  String get fadeOutNote => 'Sound fades out gently at the end';
  @override
  String timerEndsAt(String time) => 'Fades out at $time';

  @override
  String get mixesTitle => 'Mixes';
  @override
  String get yourMixes => 'Your mixes';
  @override
  String get curatedMixes => 'Curated mixes';
  @override
  String get noMixesYet => 'No saved mixes yet';
  @override
  String get noMixesHint =>
      'Play a few sounds together, then tap "Save mix" in the player.';
  @override
  String get deleteMix => 'Delete mix';
  @override
  String get rewardedTitle => 'Unlock all sounds tonight';
  @override
  String get rewardedBody =>
      'Watch one short video. All 102 sounds and mixing open for 8 hours. No card needed.';
  @override
  String get rewardedButton => 'Watch video';
  @override
  String get rewardedDone => 'Done. All sounds are open for 8 hours.';
  @override
  String get rewardedFailed =>
      'The video is not ready yet. Try again in a little while.';
  @override
  String get rewardedActive => 'All sounds are open now. Enjoy your night.';
  @override
  String get editLabel => 'Edit';
  @override
  String get removeLabel => 'Remove';
  @override
  String deleteMixConfirm(String name) =>
      'Delete "$name"? Your other mixes stay as they are.';
  @override
  String mixSoundsCount(int n) => '$n sounds';

  @override
  String get settingsTitle => 'Settings';
  @override
  String get generalSection => 'General';
  @override
  String get languageLabel => 'Language';
  @override
  String get themeLabel => 'Theme';
  @override
  String get themeSystem => 'Auto';
  @override
  String get themeLight => 'Light';
  @override
  String get themeDark => 'Dark';
  @override
  String get timerSection => 'Sleep timer';
  @override
  String get fadeDuration => 'Fade-out length';
  @override
  String get fadeShort => '30 sec';
  @override
  String get fadeMedium => '2 min';
  @override
  String get fadeLong => '5 min';
  @override
  String get keepPlayingNote =>
      'Playback continues with the screen off. Use the sleep timer to stop automatically.';
  @override
  String get aboutSection => 'About';
  @override
  String get shareApp => 'Share app';
  @override
  String get shareText =>
      'I fall asleep to this: rain, ocean waves, white noise and more, all offline.\n';
  @override
  String get shareSubject => 'Sleep Sounds: White Noise';
  @override
  String get rateApp => 'Rate the app';
  @override
  String get feedback => 'Send feedback';
  @override
  String get feedbackSubject => 'Sleep Sounds feedback';
  @override
  String get privacyPolicy => 'Privacy policy';
  @override
  String get adPrivacyOptions => 'Ad privacy options';
  @override
  String get termsOfUse => 'Terms of use';
  @override
  String get ourApps => 'More apps';
  @override
  String get aboutApp => 'About this app';
  @override
  String get version => 'Version';
  @override
  String get aboutBody =>
      'Mix ambient sounds: noise colors are generated on your device in real time, and ambient scenes are bundled real recordings. No streaming, fully offline. Your mixes and settings stay on your device. Ads that are shown are served by Google AdMob.';
  @override
  String get soundCredits => 'Sound credits';
  @override
  String get resetApp => 'Reset app data';
  @override
  String get resetConfirm =>
      'This clears your saved mixes and settings. Sounds stay available.';
  @override
  String get reset => 'Reset';
  @override
  String get pressBackAgainToExit => 'Press back again to exit';
  @override
  String get goalTitle => 'What do you want from your nights?';
  @override
  String get goalBody =>
      'Pick one. We will point you to sounds and mixes that fit.';
  @override
  String get goalFallAsleep => 'Fall asleep faster';
  @override
  String get goalStayAsleep => 'Stay asleep longer';
  @override
  String get goalBlockNoise => 'Block out noise';
  @override
  String get goalBaby => 'Soothe my baby';
  @override
  String get goalFocus => 'Focus and relax';
  @override
  String get pickedForYou => 'Picked for your goal';
  @override
  String get proName => 'Sleep Sounds Pro';
  @override
  String get proTagline => 'Every sound and tool, ready for your night';
  @override
  String get proBenefitSounds =>
      'All 39 sounds, including rain, storm and train';
  @override
  String get proBenefitMixer => 'Layer sounds and save your own mixes';
  @override
  String get notifChannelBedtime => 'Bedtime reminder';
  @override
  String get notifChannelBedtimeDesc => 'Daily reminder to wind down with sleep sounds';
  @override
  String get notifChannelTrial => 'Trial reminder';
  @override
  String get notifChannelTrialDesc => 'Reminder before a free trial ends';
  @override
  String get notifChannelWake => 'Wake-up alarm';
  @override
  String get notifChannelWakeDesc => 'Gentle wake-up sounds that fade in';
  @override
  String get proBenefitTimer => 'Sleep timer with gentle fade-out';
  @override
  String get proBenefitAds => 'Remove all ads';
  @override
  String get planWeekly => 'Weekly';
  @override
  String get planMonthly => 'Monthly';
  @override
  String get planYearly => 'Yearly';
  @override
  String get planLifetime => 'Lifetime';
  @override
  String get bestValue => 'Best value';
  @override
  String get oneTimePayment => 'One payment, yours for good';
  @override
  String perWeekLabel(String p) => '$p / week';
  @override
  String perMonthLabel(String p) => '$p / month';
  @override
  String perYearLabel(String p) => '$p / year';
  @override
  String equivWeek(String p) => 'Only $p per week';
  @override
  String saveBadge(int n) => 'Save $n%';
  @override
  String trialLine(int n, String p) => '$n-day free trial, then $p per year';
  @override
  String get trialReminder =>
      'We will remind you the day before the trial ends. Cancel anytime in your store settings.';
  @override
  String ctaTrial(int n) => 'Start $n-day free trial';
  @override
  String get ctaContinue => 'Continue';
  @override
  String get ctaUnlock => 'Unlock Pro';
  @override
  String get restorePurchases => 'Restore purchases';
  @override
  String get restoredOk => 'Pro restored. Welcome back.';
  @override
  String get restoreNone => 'No earlier purchase found for this account.';
  @override
  String get purchaseFailed =>
      'The purchase did not go through. Please try again.';
  @override
  String get offersUnavailable =>
      'Plans cannot load right now. Check your connection and try again.';
  @override
  String get tryAgain => 'Try again';
  @override
  String get closeLabel => 'Close';
  @override
  String welcomeRenewLine(String price) =>
      'First year at a discount. Then renews at $price per year until you cancel.';

  @override
  String get alarmLabel => 'Wake-up alarm';

  @override
  String get alarmSub => 'Soft sounds fade in at your wake time';

  @override
  String get alarmTitle => 'Good morning';

  @override
  String get alarmBody => 'Your wake-up sounds are starting';

  @override
  String get routinesHeader => 'Bedtime routines';

  @override
  String routineName(String id) => switch (id) {
    'wind_down' => 'Wind down',
    'nap' => 'Power nap',
    'deep' => 'Deep sleep night',
    _ => 'Baby settle',
  };

  @override
  String routineSub(int m) => 'Sounds + $m min timer';

  @override
  String get routineReminderTip => 'Set the bedtime reminder';

  @override
  String get statsTitle => 'Sleep stats';

  @override
  String get statsWeek => 'This week';

  @override
  String get statsNights => 'Nights with sounds';

  @override
  String get statsAvg => 'Average per night';

  @override
  String get statsEmpty =>
      'Nothing listened to yet. Your week fills in as you sleep with sounds.';

  @override
  String get statsLocal => 'Stored only on this device.';

  @override
  String statsDuration(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return "${h > 0 ? '$h h ' : ''}$m min";
  }

  @override
  String get soundTinRoofRain => 'Rain on Tin Roof';

  @override
  String get soundWindowRain => 'Rain on Window';

  @override
  String get soundSoftSurf => 'Soft Surf';

  @override
  String get soundMountainRiver => 'Mountain River';

  @override
  String get soundSnowWind => 'Snow Wind';

  @override
  String get soundCampfire => 'Campfire';

  @override
  String get soundSpaceHum => 'Deep Space Hum';

  @override
  String get soundShower => 'Shower';

  @override
  String get soundUnderwater => 'Underwater';

  @override
  String get soundCaveDrips => 'Cave Drips';

  @override
  String get autoRenewNote =>
      'Subscriptions renew automatically until you cancel them in your store account settings. Payment is charged to your store account when you confirm.';
  @override
  String get reasonSound => 'This sound is part of Pro.';
  @override
  String get reasonMixer => 'Layering sounds is part of Pro.';
  @override
  String get reasonTimer => 'The sleep timer is part of Pro.';
  @override
  String get reasonSession =>
      'That was your first night. Unlock all 39 sounds, mixes and the sleep timer.';
  @override
  String get offerTitle => 'A welcome offer, once';
  @override
  String offerBody(int n) =>
      '$n% off your first year of Pro. This offer is shown only once.';
  @override
  String get offerCta => 'Claim the offer';
  @override
  String get offerDismiss => 'No thanks';
  @override
  String get proActiveTitle => 'You have Pro';
  @override
  String get proActiveBody => 'All sounds and tools are unlocked.';
  @override
  String get manageSubscription => 'Manage subscription';
  @override
  String get trialReminderTitle => 'Your trial ends tomorrow';
  @override
  String get trialReminderBody =>
      'Cancel anytime in your store settings if Pro is not for you.';
  @override
  String get layerSounds => 'Layer more sounds';
  @override
  String get proBadge => 'PRO';
  @override
  String get goPro => 'Get Pro';
  @override
  String curatedMixName(String id) => switch (id) {
    'curated_rainy_night' => 'Rainy Night',
    'curated_deep_sleep' => 'Deep Sleep',
    'curated_cozy_cabin' => 'Cozy Cabin',
    'curated_focus' => 'Focus',
    'curated_baby_calm' => 'Baby Calm',
    'curated_night_train' => 'Night Train',
    'curated_forest_rain' => 'Forest Rain',
    'curated_distant_storm' => 'Distant Storm',
    _ => id,
  };
  @override
  String get soundDrizzle => 'Drizzle';
  @override
  String get soundMonsoonRain => 'Monsoon rain';
  @override
  String get soundPorchRain => 'Rain on porch';
  @override
  String get soundRainGutter => 'Rain in gutter';
  @override
  String get soundRollingThunder => 'Rolling thunder';
  @override
  String get soundApproachingStorm => 'Approaching storm';
  @override
  String get soundHeavyStorm => 'Heavy storm';
  @override
  String get soundGentleSurf => 'Gentle surf';
  @override
  String get soundDeepSwell => 'Deep swell';
  @override
  String get soundStormySea => 'Stormy sea';
  @override
  String get soundBabblingCreek => 'Babbling creek';
  @override
  String get soundSlowRiver => 'Slow river';
  @override
  String get soundFountain => 'Fountain';
  @override
  String get soundBreeze => 'Breeze';
  @override
  String get soundStormWind => 'Storm wind';
  @override
  String get soundCanyonWind => 'Canyon wind';
  @override
  String get soundWinterWind => 'Winter wind';
  @override
  String get soundCracklingFire => 'Crackling fire';
  @override
  String get soundEmbers => 'Embers';
  @override
  String get soundDeskFan => 'Desk fan';
  @override
  String get soundCeilingFan => 'Ceiling fan';
  @override
  String get soundExhaustFan => 'Exhaust fan';
  @override
  String get soundRainAndThunder => 'Rain and thunder';
  @override
  String get soundWindAndRain => 'Wind and rain';
  @override
  String get soundOceanWind => 'Ocean wind';
  @override
  String get soundFireCrickets => 'Fire and crickets';
  @override
  String get soundRainCrickets => 'Rain and crickets';
  @override
  String get soundStreamWind => 'Stream and wind';
  @override
  String get soundThunderOcean => 'Thunder over ocean';
  @override
  String get soundChimesBreeze => 'Chimes in breeze';
  @override
  String get soundWaterfallRain => 'Waterfall and rain';
  @override
  String get soundNightForest => 'Night forest';
  @override
  String get soundRainFan => 'Rain with fan';
  @override
  String get soundTrainRain => 'Train in rain';
  @override
  String get soundShushRain => 'Shush and rain';
  @override
  String get soundHeartbeatShush => 'Heartbeat and shush';
  @override
  String get soundBrownRain => 'Brown noise and rain';
  @override
  String get soundPinkOcean => 'Pink noise and ocean';
  @override
  String get soundAirplaneRain => 'Airplane in rain';
  @override
  String get soundCarRain => 'Car ride in rain';
  @override
  String get soundWhiteFan => 'White noise and fan';
  @override
  String get soundBrownWind => 'Brown noise and wind';
  @override
  String get soundPinkRain => 'Pink noise and rain';
  @override
  String get soundFireWind => 'Fire and wind';
  @override
  String get soundStreamCrickets => 'Stream and crickets';
  @override
  String get soundChimesRain => 'Chimes in rain';
  @override
  String get soundCaveWind => 'Cave drips and wind';
}

class ArStrings extends Strings {
  @override
  String get appName => 'أصوات النوم: ضوضاء بيضاء';

  @override
  String get welcomeTitle => 'نَم أسرع';
  @override
  String get welcomeBody =>
      'أصوات مطر مهدئة، أمواج بحر، ضوضاء بيضاء وأكثر، تتولد مباشرة على هاتفك.';
  @override
  String get mixTitle => 'امزج صوتك المثالي';
  @override
  String get mixBody =>
      'ركّب الأصوات فوق بعضها واضبط صوت كل واحد: مطر على أمواج، رعد فوق ضوضاء بنية. واحفظ خلطاتك.';
  @override
  String get timerTitle => 'مؤقت نوم مع خفوت تدريجي';
  @override
  String get timerBody =>
      'استغرق في النوم بينما يخفت الصوت بلطف. لا صمت مفاجئ.';
  @override
  String get offlineTitle => 'يعمل دون إنترنت';
  @override
  String get offlineBody =>
      'كل صوت يُولَّد على جهازك. لا بث ولا حاجة إلى حساب.';
  @override
  String get getStarted => 'ابدأ';
  @override
  String get next => 'التالي';
  @override
  String get skip => 'تخطَّ';

  @override
  String get navSounds => 'الأصوات';
  @override
  String get navMixes => 'الخلطات';
  @override
  String get navSettings => 'الإعدادات';

  @override
  String get soundsTitle => 'الأصوات';
  @override
  String get searchHint => 'ابحث عن صوت';
  @override
  String get tapToPlay => 'اضغط للتشغيل';
  @override
  String get preparing => 'جارٍ التحضير...';
  @override
  String get catAll => 'الكل';
  @override
  String get catNoise => 'ضوضاء';
  @override
  String get catWater => 'ماء';
  @override
  String get catNature => 'طبيعة';
  @override
  String get catHome => 'المنزل';
  @override
  String get catTravel => 'سفر';
  @override
  String get catBaby => 'رضّع';
  @override
  String get babyVolumeNote =>
      'للرضّع: اخفض الصوت وأبعد الهاتف عن المهد. يحذر موقع الأكاديمية الأمريكية لطب الأطفال (healthychildren.org) من أن الضوضاء العالية قد تضر بسمع الأطفال.';

  @override
  String get soundWhiteNoise => 'ضوضاء بيضاء';
  @override
  String get soundPinkNoise => 'ضوضاء وردية';
  @override
  String get soundBrownNoise => 'ضوضاء بنية';
  @override
  String get soundRain => 'مطر';
  @override
  String get soundHeavyRain => 'مطر غزير';
  @override
  String get soundThunderstorm => 'عاصفة رعدية';
  @override
  String get soundOcean => 'أمواج البحر';
  @override
  String get soundStream => 'جدول ماء';
  @override
  String get soundWaterfall => 'شلال';
  @override
  String get soundWind => 'رياح';
  @override
  String get soundCrickets => 'صرصرة الليل';
  @override
  String get soundFireplace => 'موقد نار';
  @override
  String get soundBees => 'نحل';
  @override
  String get soundCatPurr => 'خرخرة قطة';
  @override
  String get soundDawnBirds => 'طيور الفجر';
  @override
  String get soundForestMorning => 'صباح الغابة';
  @override
  String get soundFrogsPond => 'ضفادع البركة';
  @override
  String get soundHelicopter => 'مروحية';
  @override
  String get soundLibrary => 'مكتبة';
  @override
  String get soundLoons => 'طيور الغواص';
  @override
  String get soundOwlNight => 'بومة الليل';
  @override
  String get soundRainTent => 'مطر على الخيمة';
  @override
  String get soundRiverFlow => 'تدفق النهر';
  @override
  String get soundSeaWavesRocks => 'أمواج على الصخور';
  @override
  String get soundSeagulls => 'نوارس';
  @override
  String get soundTibetanBowl => 'وعاء التبت';
  @override
  String get soundWhale => 'غناء الحوت';
  @override
  String get soundWindTrees => 'رياح في الأشجار';
  @override
  String get soundFan => 'مروحة';
  @override
  String get soundAirConditioner => 'مكيف هواء';
  @override
  String get soundHairDryer => 'مجفف شعر';
  @override
  String get soundAirplane => 'مقصورة طائرة';
  @override
  String get soundCarRide => 'رحلة سيارة';
  @override
  String get bedtimeReminder => 'تذكير وقت النوم';
  @override
  String get reminderOff => 'متوقف';
  @override
  String get reminderTitle => 'حان وقت الاسترخاء';
  @override
  String get reminderBody => 'شغّل أصوات النوم واستسلم للنوم.';
  @override
  String get reminderDenied =>
      'الإشعارات متوقفة. اسمح بها من إعدادات النظام لتصلك التذكيرات.';
  @override
  String get soundGreenNoise => 'ضوضاء خضراء';
  @override
  String get soundRainLeaves => 'مطر على الأوراق';
  @override
  String get soundDistantThunder => 'رعد بعيد';
  @override
  String get soundBrook => 'جدول متدفق';
  @override
  String get soundWindChimes => 'أجراس الريح';
  @override
  String get soundTrain => 'قطار الليل';
  @override
  String get soundWashingMachine => 'غسالة';
  @override
  String get soundHeartbeat => 'نبض القلب';
  @override
  String get soundBabyShush => 'صوت الششش';
  @override
  String get soundBabyWomb => 'نبض الرحم';
  @override
  String get soundBabyPink => 'ضوضاء وردية ناعمة';
  @override
  String get soundBabyFan => 'مروحة هادئة';
  @override
  String get catFavorites => 'المفضلة';
  @override
  String get nightClock => 'ساعة الليل';
  @override
  String get customTimer => 'مخصص';
  @override
  String get noFavorites => 'اضغط مطولًا على صوت لإضافته إلى المفضلة.';
  @override
  String get noFavoritesTitle => 'لا أصوات مفضلة بعد';
  @override
  String get noSearchResults => 'لا توجد أصوات تطابق بحثك';
  @override
  String get soundLoadError => 'تعذّر تجهيز هذا الصوت. حاول مرة أخرى.';
  @override
  String get tapToExit => 'اضغط للخروج';

  @override
  String get nowPlaying => 'يُشغَّل الآن';
  @override
  String get mixer => 'المزج';
  @override
  String get pause => 'إيقاف مؤقت';
  @override
  String get play => 'تشغيل';
  @override
  String get stopAll => 'إيقاف الكل';
  @override
  String get saveMix => 'حفظ الخلطة';
  @override
  String get mixSaved => 'حُفظت الخلطة';
  @override
  String get nameYourMix => 'سمِّ خلطتك';
  @override
  String get save => 'حفظ';
  @override
  String get cancel => 'إلغاء';
  @override
  String get sleepTimer => 'مؤقت النوم';
  @override
  String get timerOff => 'إيقاف';
  @override
  String timerMinutes(int m) => '$m د';
  @override
  String timerHours(int h) => '$h س';
  @override
  String get fadeOutNote => 'يخفت الصوت بلطف في النهاية';
  @override
  String timerEndsAt(String time) => 'يخفت عند $time';

  @override
  String get mixesTitle => 'الخلطات';
  @override
  String get yourMixes => 'خلطاتك';
  @override
  String get curatedMixes => 'خلطات جاهزة';
  @override
  String get noMixesYet => 'لا خلطات محفوظة بعد';
  @override
  String get noMixesHint =>
      'شغّل بضعة أصوات معًا ثم اضغط "حفظ الخلطة" في المشغّل.';
  @override
  String get deleteMix => 'حذف الخلطة';
  @override
  String get rewardedTitle => 'افتح كل الأصوات الليلة';
  @override
  String get rewardedBody =>
      'شاهد فيديو قصيرًا واحدًا. تُفتح الأصوات الـ102 كلها والمزج لمدة 8 ساعات. لا حاجة لبطاقة.';
  @override
  String get rewardedButton => 'شاهد الفيديو';
  @override
  String get rewardedDone => 'تم. كل الأصوات مفتوحة لمدة 8 ساعات.';
  @override
  String get rewardedFailed => 'الفيديو غير جاهز بعد. حاول بعد قليل.';
  @override
  String get rewardedActive => 'كل الأصوات مفتوحة الآن. ليلة هادئة.';
  @override
  String get editLabel => 'تعديل';
  @override
  String get removeLabel => 'إزالة';
  @override
  String deleteMixConfirm(String name) =>
      'حذف "$name"؟ تبقى خلطاتك الأخرى كما هي.';
  @override
  String mixSoundsCount(int n) => '$n أصوات';

  @override
  String get settingsTitle => 'الإعدادات';
  @override
  String get generalSection => 'عام';
  @override
  String get languageLabel => 'اللغة';
  @override
  String get themeLabel => 'المظهر';
  @override
  String get themeSystem => 'تلقائي';
  @override
  String get themeLight => 'فاتح';
  @override
  String get themeDark => 'داكن';
  @override
  String get timerSection => 'مؤقت النوم';
  @override
  String get fadeDuration => 'مدة الخفوت';
  @override
  String get fadeShort => '٣٠ ثانية';
  @override
  String get fadeMedium => 'دقيقتان';
  @override
  String get fadeLong => '٥ دقائق';
  @override
  String get keepPlayingNote =>
      'يستمر التشغيل والشاشة مطفأة. استخدم مؤقت النوم للإيقاف التلقائي.';
  @override
  String get aboutSection => 'حول';
  @override
  String get shareApp => 'مشاركة التطبيق';
  @override
  String get shareText =>
      'أنام على هذه الأصوات: مطر، أمواج بحر، ضوضاء بيضاء وأكثر، وكلها دون إنترنت.\n';
  @override
  String get shareSubject => 'أصوات النوم: ضوضاء بيضاء';
  @override
  String get rateApp => 'قيّم التطبيق';
  @override
  String get feedback => 'أرسل ملاحظات';
  @override
  String get feedbackSubject => 'ملاحظات تطبيق أصوات النوم';
  @override
  String get privacyPolicy => 'سياسة الخصوصية';
  @override
  String get adPrivacyOptions => 'خيارات خصوصية الإعلانات';
  @override
  String get termsOfUse => 'شروط الاستخدام';
  @override
  String get ourApps => 'تطبيقات أخرى';
  @override
  String get aboutApp => 'عن التطبيق';
  @override
  String get version => 'الإصدار';
  @override
  String get aboutBody =>
      'امزج أصواتًا محيطة: أصوات الضوضاء تُولَّد على جهازك لحظيًا، والمشاهد المحيطة تسجيلات حقيقية مضمّنة. لا بث، وتعمل دون إنترنت بالكامل. خلطاتك وإعداداتك تبقى على جهازك. الإعلانات التي تظهر تقدمها Google AdMob.';
  @override
  String get soundCredits => 'مصادر الأصوات';
  @override
  String get resetApp => 'إعادة تعيين بيانات التطبيق';
  @override
  String get resetConfirm =>
      'سيمحو هذا خلطاتك المحفوظة وإعداداتك. تبقى الأصوات متاحة.';
  @override
  String get reset => 'إعادة تعيين';
  @override
  String get pressBackAgainToExit => 'اضغط رجوع مرة أخرى للخروج';
  @override
  String get goalTitle => 'ماذا تريد من لياليك؟';
  @override
  String get goalBody =>
      'اختر هدفًا واحدًا. سنرشح لك الأصوات والخلطات المناسبة.';
  @override
  String get goalFallAsleep => 'أنام أسرع';
  @override
  String get goalStayAsleep => 'أنام لفترة أطول';
  @override
  String get goalBlockNoise => 'حجب الضوضاء';
  @override
  String get goalBaby => 'تهدئة طفلي';
  @override
  String get goalFocus => 'التركيز والاسترخاء';
  @override
  String get pickedForYou => 'مختار لهدفك';
  @override
  String get proName => 'أصوات النوم برو';
  @override
  String get proTagline => 'كل الأصوات والأدوات جاهزة لليلتك';
  @override
  String get proBenefitSounds =>
      'كل الأصوات الـ39 ومنها المطر والعاصفة والقطار';
  @override
  String get proBenefitMixer => 'امزج الأصوات';
  @override
  String get notifChannelBedtime => 'تذكير وقت النوم';
  @override
  String get notifChannelBedtimeDesc => 'تذكير يومي بالاسترخاء مع أصوات النوم';
  @override
  String get notifChannelTrial => 'تذكير التجربة';
  @override
  String get notifChannelTrialDesc => 'تذكير قبل انتهاء التجربة المجانية';
  @override
  String get notifChannelWake => 'منبه الاستيقاظ';
  @override
  String get notifChannelWakeDesc => 'أصوات استيقاظ لطيفة تعلو تدريجياً';
  @override
  String get proBenefitTimer => 'مؤقت النوم مع خفوت تدريجي';
  @override
  String get proBenefitAds => 'إزالة كل الإعلانات';
  @override
  String get planWeekly => 'أسبوعي';
  @override
  String get planMonthly => 'شهري';
  @override
  String get planYearly => 'سنوي';
  @override
  String get planLifetime => 'مدى الحياة';
  @override
  String get bestValue => 'الأفضل قيمة';
  @override
  String get oneTimePayment => 'دفعة واحدة وتبقى لك';
  @override
  String perWeekLabel(String p) => '$p / أسبوع';
  @override
  String perMonthLabel(String p) => '$p / شهر';
  @override
  String perYearLabel(String p) => '$p / سنة';
  @override
  String equivWeek(String p) => 'فقط $p في الأسبوع';
  @override
  String saveBadge(int n) => 'وفّر $n بالمئة';
  @override
  String trialLine(int n, String p) => 'تجربة مجانية $n أيام، ثم $p في السنة';
  @override
  String get trialReminder =>
      'سنذكّرك قبل انتهاء التجربة بيوم. يمكنك الإلغاء في أي وقت من إعدادات المتجر.';
  @override
  String ctaTrial(int n) => 'ابدأ تجربة مجانية $n أيام';
  @override
  String get ctaContinue => 'متابعة';
  @override
  String get ctaUnlock => 'افتح برو';
  @override
  String get restorePurchases => 'استعادة المشتريات';
  @override
  String get restoredOk => 'تمت استعادة برو. أهلًا بعودتك.';
  @override
  String get restoreNone => 'لم نجد مشتريات سابقة لهذا الحساب.';
  @override
  String get purchaseFailed => 'لم تكتمل عملية الشراء. حاول مرة أخرى.';
  @override
  String get offersUnavailable =>
      'تعذّر تحميل الخطط الآن. تحقق من الاتصال وحاول مرة أخرى.';
  @override
  String get tryAgain => 'حاول مرة أخرى';
  @override
  String get closeLabel => 'إغلاق';
  @override
  String welcomeRenewLine(String price) =>
      'السنة الأولى بسعر مخفّض. بعدها يتجدد بسعر $price في السنة حتى تلغيه.';

  @override
  String get alarmLabel => 'منبّه الاستيقاظ';

  @override
  String get alarmSub => 'تعلو أصوات هادئة تدريجيًا في وقت استيقاظك';

  @override
  String get alarmTitle => 'صباح الخير';

  @override
  String get alarmBody => 'بدأت أصوات الاستيقاظ';

  @override
  String get routinesHeader => 'روتين النوم';

  @override
  String routineName(String id) => switch (id) {
    'wind_down' => 'استرخاء قبل النوم',
    'nap' => 'قيلولة سريعة',
    'deep' => 'ليلة نوم عميق',
    _ => 'تهدئة الرضيع',
  };

  @override
  String routineSub(int m) => 'أصوات + مؤقت $m دقيقة';

  @override
  String get routineReminderTip => 'اضبط تذكير وقت النوم';

  @override
  String get statsTitle => 'إحصاءات النوم';

  @override
  String get statsWeek => 'هذا الأسبوع';

  @override
  String get statsNights => 'ليالٍ مع الأصوات';

  @override
  String get statsAvg => 'المتوسط لكل ليلة';

  @override
  String get statsEmpty => 'لا استماع بعد. يمتلئ أسبوعك كلما نمت مع الأصوات.';

  @override
  String get statsLocal => 'محفوظة على هذا الجهاز فقط.';

  @override
  String statsDuration(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return "${h > 0 ? '$h س ' : ''}$m د";
  }

  @override
  String get soundTinRoofRain => 'مطر على سقف معدني';

  @override
  String get soundWindowRain => 'مطر على النافذة';

  @override
  String get soundSoftSurf => 'موج هادئ';

  @override
  String get soundMountainRiver => 'نهر جبلي';

  @override
  String get soundSnowWind => 'رياح الثلج';

  @override
  String get soundCampfire => 'نار المخيم';

  @override
  String get soundSpaceHum => 'طنين الفضاء العميق';

  @override
  String get soundShower => 'دش الاستحمام';

  @override
  String get soundUnderwater => 'تحت الماء';

  @override
  String get soundCaveDrips => 'قطرات الكهف';

  @override
  String get autoRenewNote =>
      'تتجدد الاشتراكات تلقائيًا حتى تلغيها من إعدادات حسابك في المتجر. يُخصم المبلغ من حسابك في المتجر عند التأكيد.';
  @override
  String get reasonSound => 'هذا الصوت ضمن برو.';
  @override
  String get reasonMixer => 'دمج الأصوات ضمن برو.';
  @override
  String get reasonTimer => 'مؤقت النوم ضمن برو.';
  @override
  String get reasonSession =>
      'كانت هذه ليلتك الأولى. افتح كل الأصوات الـ39 والخلطات ومؤقت النوم.';
  @override
  String get offerTitle => 'عرض ترحيب، مرة واحدة';
  @override
  String offerBody(int n) =>
      'خصم $n% على سنتك الأولى في برو. يظهر هذا العرض مرة واحدة فقط.';
  @override
  String get offerCta => 'احصل على العرض';
  @override
  String get offerDismiss => 'لا شكرًا';
  @override
  String get proActiveTitle => 'أنت مشترك في برو';
  @override
  String get proActiveBody => 'كل الأصوات والأدوات مفتوحة.';
  @override
  String get manageSubscription => 'إدارة الاشتراك';
  @override
  String get trialReminderTitle => 'تنتهي تجربتك غدًا';
  @override
  String get trialReminderBody =>
      'يمكنك الإلغاء في أي وقت من إعدادات المتجر إذا لم يناسبك برو.';
  @override
  String get layerSounds => 'أضف صوتًا آخر';
  @override
  String get proBadge => 'برو';
  @override
  String get goPro => 'احصل على برو';
  @override
  String curatedMixName(String id) => switch (id) {
    'curated_rainy_night' => 'ليلة ممطرة',
    'curated_deep_sleep' => 'نوم عميق',
    'curated_cozy_cabin' => 'كوخ دافئ',
    'curated_focus' => 'تركيز',
    'curated_baby_calm' => 'هدوء الطفل',
    'curated_night_train' => 'قطار الليل',
    'curated_forest_rain' => 'مطر الغابة',
    'curated_distant_storm' => 'عاصفة بعيدة',
    _ => id,
  };
  @override
  String get soundDrizzle => 'رذاذ خفيف';
  @override
  String get soundMonsoonRain => 'مطر موسمي';
  @override
  String get soundPorchRain => 'مطر على الشرفة';
  @override
  String get soundRainGutter => 'مطر في المزراب';
  @override
  String get soundRollingThunder => 'رعد متداول';
  @override
  String get soundApproachingStorm => 'عاصفة تقترب';
  @override
  String get soundHeavyStorm => 'عاصفة شديدة';
  @override
  String get soundGentleSurf => 'أمواج هادئة';
  @override
  String get soundDeepSwell => 'مد عميق';
  @override
  String get soundStormySea => 'بحر عاصف';
  @override
  String get soundBabblingCreek => 'جدول مرقرق';
  @override
  String get soundSlowRiver => 'نهر بطيء';
  @override
  String get soundFountain => 'نافورة';
  @override
  String get soundBreeze => 'نسيم عليل';
  @override
  String get soundStormWind => 'ريح عاصفة';
  @override
  String get soundCanyonWind => 'ريح الوادي';
  @override
  String get soundWinterWind => 'ريح الشتاء';
  @override
  String get soundCracklingFire => 'نار تطرق';
  @override
  String get soundEmbers => 'جمر متقد';
  @override
  String get soundDeskFan => 'مروحة مكتب';
  @override
  String get soundCeilingFan => 'مروحة سقف';
  @override
  String get soundExhaustFan => 'مروحة شفط';
  @override
  String get soundRainAndThunder => 'مطر ورعد';
  @override
  String get soundWindAndRain => 'ريح ومطر';
  @override
  String get soundOceanWind => 'ريح المحيط';
  @override
  String get soundFireCrickets => 'نار وصراصير';
  @override
  String get soundRainCrickets => 'مطر وصراصير';
  @override
  String get soundStreamWind => 'جدول وريح';
  @override
  String get soundThunderOcean => 'رعد فوق المحيط';
  @override
  String get soundChimesBreeze => 'أجراس في النسيم';
  @override
  String get soundWaterfallRain => 'شلال ومطر';
  @override
  String get soundNightForest => 'غابة الليل';
  @override
  String get soundRainFan => 'مطر مع مروحة';
  @override
  String get soundTrainRain => 'قطار في المطر';
  @override
  String get soundShushRain => 'هسهسة ومطر';
  @override
  String get soundHeartbeatShush => 'نبض وهسهسة';
  @override
  String get soundBrownRain => 'ضجيج بني ومطر';
  @override
  String get soundPinkOcean => 'ضجيج وردي ومحيط';
  @override
  String get soundAirplaneRain => 'طائرة في المطر';
  @override
  String get soundCarRain => 'قيادة في المطر';
  @override
  String get soundWhiteFan => 'ضجيج أبيض ومروحة';
  @override
  String get soundBrownWind => 'ضجيج بني وريح';
  @override
  String get soundPinkRain => 'ضجيج وردي ومطر';
  @override
  String get soundFireWind => 'نار وريح';
  @override
  String get soundStreamCrickets => 'جدول وصراصير';
  @override
  String get soundChimesRain => 'أجراس في المطر';
  @override
  String get soundCaveWind => 'قطرات كهف وريح';
}

/// Language preference: 'system' or one of [kLanguages].
Strings stringsFor(String languageCode) => switch (languageCode) {
  'ar' => ArStrings(),
  'tr' => TrStrings(),
  'de' => DeStrings(),
  'es' => EsStrings(),
  'fr' => FrStrings(),
  _ => EnStrings(),
};

/// Languages the UI supports (code, native name).
const kLanguages = <(String, String)>[
  ('en', 'English'),
  ('ar', 'العربية'),
  ('tr', 'Türkçe'),
  ('de', 'Deutsch'),
  ('es', 'Español'),
  ('fr', 'Français'),
];

final stringsProvider = Provider<Strings>((ref) {
  // Safe default: device locale, English as fallback. app.dart overrides
  // this with the user's chosen language for the widget tree, but providers
  // resolved in the root container (audio engine, notification handler) get
  // this default. It must never throw: a sound tap reads it for the media
  // notification title (field failure 6 Dec 2026).
  try {
    final device = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    return stringsFor(device);
  } catch (_) {
    return EnStrings();
  }
});
