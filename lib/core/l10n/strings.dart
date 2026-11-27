import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  String get catFavorites;
  String get nightClock;
  String get customTimer;
  String get noFavorites;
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
  String get resetApp;
  String get resetConfirm;
  String get reset;
  String get pressBackAgainToExit;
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
      'Drift off while the sound gently fades away. No sudden silence, no battery drain all night.';
  @override
  String get offlineTitle => 'Works fully offline';
  @override
  String get offlineBody =>
      'Every sound is synthesized on your device. No streaming, no accounts, no ads in your way.';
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
  String get reminderDenied => 'Notifications are off. Allow them in system settings to get reminders.';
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
  String get catFavorites => 'Favorites';
  @override
  String get nightClock => 'Night clock';
  @override
  String get customTimer => 'Custom';
  @override
  String get noFavorites => 'Long-press a sound to add it to Favorites.';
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
      'All sounds are generated on your device in real time: no streaming, no tracking, fully offline. Nothing you play ever leaves your phone.';
  @override
  String get resetApp => 'Reset app data';
  @override
  String get resetConfirm =>
      'This clears your saved mixes and settings. Sounds stay available.';
  @override
  String get reset => 'Reset';
  @override
  String get pressBackAgainToExit => 'Press back again to exit';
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
      'استغرق في النوم بينما يخفت الصوت بلطف. لا صمت مفاجئ ولا استهلاك للبطارية طوال الليل.';
  @override
  String get offlineTitle => 'يعمل دون إنترنت';
  @override
  String get offlineBody =>
      'كل صوت يُولَّد على جهازك. لا بث، لا حسابات، لا إعلانات تعترض طريقك.';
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
  String get reminderDenied => 'الإشعارات متوقفة. اسمح بها من إعدادات النظام لتصلك التذكيرات.';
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
  String get catFavorites => 'المفضلة';
  @override
  String get nightClock => 'ساعة الليل';
  @override
  String get customTimer => 'مخصص';
  @override
  String get noFavorites => 'اضغط مطولًا على صوت لإضافته إلى المفضلة.';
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
  String get noMixesHint => 'شغّل بضعة أصوات معًا ثم اضغط "حفظ الخلطة" في المشغّل.';
  @override
  String get deleteMix => 'حذف الخلطة';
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
      'جميع الأصوات تُولَّد على جهازك لحظيًا: لا بث، لا تتبع، وتعمل دون إنترنت بالكامل. لا شيء مما تسمعه يغادر هاتفك.';
  @override
  String get resetApp => 'إعادة تعيين بيانات التطبيق';
  @override
  String get resetConfirm => 'سيمحو هذا خلطاتك المحفوظة وإعداداتك. تبقى الأصوات متاحة.';
  @override
  String get reset => 'إعادة تعيين';
  @override
  String get pressBackAgainToExit => 'اضغط رجوع مرة أخرى للخروج';
}

/// Language preference: 'system' | 'en' | 'ar'.
Strings stringsFor(String languageCode) =>
    languageCode == 'ar' ? ArStrings() : EnStrings();

final stringsProvider = Provider<Strings>((ref) {
  throw UnimplementedError('override in app.dart');
});
