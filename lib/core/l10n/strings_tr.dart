import 'strings.dart';

/// TR strings. Extends the English contract; every member is overridden
/// (checked by test/strings_test.dart), so nothing falls back to English.
class TrStrings extends EnStrings {
  @override
  String get appName => 'Uyku Sesleri: Beyaz Gürültü';
  @override
  String get welcomeTitle => 'Daha hızlı uykuya dal';
  @override
  String get welcomeBody =>
      'Sakinleştirici yağmur, okyanus dalgaları, beyaz gürültü ve daha fazlası, doğrudan telefonunda üretilir.';
  @override
  String get mixTitle => 'Kendi mükemmel sesini karıştır';
  @override
  String get mixBody =>
      'Sesleri üst üste ekle, her birinin ses seviyesini ayarla: okyanusun üstüne yağmur, kahverengi gürültünün üstüne gök gürültüsü. Karışımlarını kaydet.';
  @override
  String get timerTitle => 'Yumuşakça kısılan uyku zamanlayıcısı';
  @override
  String get timerBody =>
      'Ses usulca kısılırken uykuya dal. Ani sessizlik yok.';
  @override
  String get offlineTitle => 'Tamamen çevrimdışı çalışır';
  @override
  String get offlineBody =>
      'Her ses cihazında üretilir. Akış yok, hesap gerekmez.';
  @override
  String get getStarted => 'Başla';
  @override
  String get next => 'İleri';
  @override
  String get skip => 'Atla';
  @override
  String get navSounds => 'Sesler';
  @override
  String get navMixes => 'Karışımlar';
  @override
  String get navSettings => 'Ayarlar';
  @override
  String get soundsTitle => 'Sesler';
  @override
  String get searchHint => 'Ses ara';
  @override
  String get tapToPlay => 'Çalmak için dokun';
  @override
  String get preparing => 'Hazırlanıyor...';
  @override
  String get catAll => 'Tümü';
  @override
  String get catNoise => 'Gürültü';
  @override
  String get catWater => 'Su';
  @override
  String get catNature => 'Doğa';
  @override
  String get catHome => 'Ev';
  @override
  String get catTravel => 'Yolculuk';
  @override
  String get catBaby => 'Bebek';
  @override
  String get babyVolumeNote =>
      'Bebekler için: sesi kısın ve telefonu beşikten uzakta tutun. Amerikan Pediatri Akademisi\'nin sitesi (healthychildren.org) yüksek gürültünün çocukların işitmesine zarar verebileceği konusunda uyarıyor.';
  @override
  String get soundBabyShush => 'Şşş sesi';
  @override
  String get soundBabyWomb => 'Rahim kalp atışı';
  @override
  String get soundBabyPink => 'Yumuşak pembe gürültü';
  @override
  String get soundBabyFan => 'Yumuşak vantilatör';
  @override
  String get soundWhiteNoise => 'Beyaz Gürültü';
  @override
  String get soundPinkNoise => 'Pembe Gürültü';
  @override
  String get soundBrownNoise => 'Kahverengi Gürültü';
  @override
  String get soundRain => 'Yağmur';
  @override
  String get soundHeavyRain => 'Şiddetli Yağmur';
  @override
  String get soundThunderstorm => 'Gök Gürültülü Fırtına';
  @override
  String get soundOcean => 'Okyanus Dalgaları';
  @override
  String get soundStream => 'Nehir Akıntısı';
  @override
  String get soundWaterfall => 'Şelale';
  @override
  String get soundWind => 'Rüzgar';
  @override
  String get soundCrickets => 'Gece Cırcır Böcekleri';
  @override
  String get soundFireplace => 'Şömine';
  @override
  String get soundBees => 'Arılar';
  @override
  String get soundCatPurr => 'Kedi mırlaması';
  @override
  String get soundDawnBirds => 'Şafak kuşları';
  @override
  String get soundForestMorning => 'Orman sabahı';
  @override
  String get soundFrogsPond => 'Göl kurbağaları';
  @override
  String get soundHelicopter => 'Helikopter';
  @override
  String get soundLibrary => 'Kütüphane';
  @override
  String get soundLoons => 'Dalgıç kuşları';
  @override
  String get soundOwlNight => 'Gece baykuşu';
  @override
  String get soundRainTent => 'Çadıra yağmur';
  @override
  String get soundRiverFlow => 'Nehir akışı';
  @override
  String get soundSeaWavesRocks => 'Kayalarda dalgalar';
  @override
  String get soundSeagulls => 'Martılar';
  @override
  String get soundTibetanBowl => 'Tibet kasesi';
  @override
  String get soundWhale => 'Balina şarkısı';
  @override
  String get soundWindTrees => 'Ağaçlarda rüzgar';
  @override
  String get soundFan => 'Vantilatör';
  @override
  String get soundAirConditioner => 'Klima';
  @override
  String get soundHairDryer => 'Saç Kurutma Makinesi';
  @override
  String get soundAirplane => 'Uçak Kabini';
  @override
  String get soundCarRide => 'Araba Yolculuğu';
  @override
  String get bedtimeReminder => 'Yatma vakti hatırlatıcısı';
  @override
  String get reminderOff => 'Kapalı';
  @override
  String get reminderTitle => 'Dinlenme zamanı';
  @override
  String get reminderBody => 'Uyku seslerini başlat ve uykuya dal.';
  @override
  String get reminderDenied =>
      'Bildirimler kapalı. Hatırlatıcı almak için sistem ayarlarından izin ver.';
  @override
  String get soundGreenNoise => 'Yeşil Gürültü';
  @override
  String get soundRainLeaves => 'Yapraklara Yağmur';
  @override
  String get soundDistantThunder => 'Uzaktan Gök Gürültüsü';
  @override
  String get soundBrook => 'Çağlayan Dere';
  @override
  String get soundWindChimes => 'Rüzgar Çanları';
  @override
  String get soundTrain => 'Gece Treni';
  @override
  String get soundWashingMachine => 'Çamaşır Makinesi';
  @override
  String get soundHeartbeat => 'Kalp Atışı';
  @override
  String get catFavorites => 'Favoriler';
  @override
  String get nightClock => 'Gece saati';
  @override
  String get customTimer => 'Özel';
  @override
  String get noFavorites => 'Favorilere eklemek için bir sese uzun bas.';
  @override
  String get noFavoritesTitle => 'Henüz favori ses yok';
  @override
  String get noSearchResults => 'Aramanla eşleşen ses yok';
  @override
  String get soundLoadError => 'Bu ses hazırlanamadı. Tekrar dene.';
  @override
  String get tapToExit => 'Çıkmak için dokun';
  @override
  String get nowPlaying => 'Şimdi çalıyor';
  @override
  String get mixer => 'Mikser';
  @override
  String get pause => 'Duraklat';
  @override
  String get play => 'Oynat';
  @override
  String get stopAll => 'Hepsini durdur';
  @override
  String get saveMix => 'Karışımı kaydet';
  @override
  String get mixSaved => 'Karışım kaydedildi';
  @override
  String get nameYourMix => 'Karışımına ad ver';
  @override
  String get save => 'Kaydet';
  @override
  String get cancel => 'İptal';
  @override
  String get sleepTimer => 'Uyku zamanlayıcısı';
  @override
  String get timerOff => 'Kapalı';
  @override
  String timerMinutes(int m) => '$m dk';
  @override
  String timerHours(int h) => '$h sa';
  @override
  String get fadeOutNote => 'Ses sonunda yavaşça kısılır';
  @override
  String timerEndsAt(String time) => '$time saatinde kısılır';
  @override
  String get mixesTitle => 'Karışımlar';
  @override
  String get yourMixes => 'Karışımların';
  @override
  String get curatedMixes => 'Hazır karışımlar';
  @override
  String get noMixesYet => 'Henüz kayıtlı karışım yok';
  @override
  String get noMixesHint =>
      'Birkaç sesi birlikte çal, sonra oynatıcıda "Karışımı kaydet"e dokun.';
  @override
  String get deleteMix => 'Karışımı sil';
  @override
  String get rewardedTitle => 'Bu gece tüm sesleri aç';
  @override
  String get rewardedBody =>
      'Kısa bir video izle. 102 sesin tamamı ve karıştırma 8 saat açılır. Kart gerekmez.';
  @override
  String get rewardedButton => 'Video izle';
  @override
  String get rewardedFailed =>
      'Video henüz hazır değil. Birazdan tekrar dene.';
  @override
  String get rewardedDone => 'Tamam. Tüm sesler 8 saat açık.';
  @override
  String get rewardedActive => 'Tüm sesler şimdi açık. İyi geceler.';
  @override
  String get editLabel => 'Düzenle';
  @override
  String get removeLabel => 'Kaldır';
  @override
  String deleteMixConfirm(String name) =>
      '"$name" silinsin mi? Diğer karışımların kalır.';
  @override
  String mixSoundsCount(int n) => '$n ses';
  @override
  String get settingsTitle => 'Ayarlar';
  @override
  String get generalSection => 'Genel';
  @override
  String get languageLabel => 'Dil';
  @override
  String get themeLabel => 'Tema';
  @override
  String get themeSystem => 'Oto';
  @override
  String get themeLight => 'Açık';
  @override
  String get themeDark => 'Koyu';
  @override
  String get timerSection => 'Uyku zamanlayıcısı';
  @override
  String get fadeDuration => 'Kısılma süresi';
  @override
  String get fadeShort => '30 sn';
  @override
  String get fadeMedium => '2 dk';
  @override
  String get fadeLong => '5 dk';
  @override
  String get keepPlayingNote =>
      'Ekran kapalıyken de çalmaya devam eder. Otomatik durdurmak için uyku zamanlayıcısını kullan.';
  @override
  String get aboutSection => 'Hakkında';
  @override
  String get shareApp => 'Uygulamayı paylaş';
  @override
  String get shareText =>
      'Ben bununla uyuyorum: yağmur, okyanus dalgaları, beyaz gürültü ve daha fazlası, hepsi çevrimdışı.\n';
  @override
  String get shareSubject => 'Uyku Sesleri: Beyaz Gürültü';
  @override
  String get rateApp => 'Uygulamayı puanla';
  @override
  String get feedback => 'Geri bildirim gönder';
  @override
  String get feedbackSubject => 'Uyku Sesleri geri bildirimi';
  @override
  String get privacyPolicy => 'Gizlilik politikası';
  @override
  String get adPrivacyOptions => 'Reklam gizlilik seçenekleri';
  @override
  String get termsOfUse => 'Kullanım koşulları';
  @override
  String get ourApps => 'Diğer uygulamalar';
  @override
  String get aboutApp => 'Bu uygulama hakkında';
  @override
  String get version => 'Sürüm';
  @override
  String get aboutBody =>
      'Ortam seslerini karıştır: gürültü renkleri cihazında gerçek zamanlı üretilir, ortam sahneleri ise uygulamayla gelen gerçek kayıtlardır. Yayın yok, tamamen çevrimdışı çalışır. Karışımların ve ayarların cihazında kalır. Gösterilen reklamlar Google AdMob tarafından sunulur.';
  @override
  String get soundCredits => 'Ses kaynakları';
  @override
  String get resetApp => 'Uygulama verilerini sıfırla';
  @override
  String get resetConfirm =>
      'Bu işlem kayıtlı karışımlarını ve ayarlarını siler. Sesler kullanılabilir kalır.';
  @override
  String get reset => 'Sıfırla';
  @override
  String get pressBackAgainToExit => 'Çıkmak için tekrar geri bas';
  @override
  String get goalTitle => 'Gecelerinden ne bekliyorsun?';
  @override
  String get goalBody =>
      'Birini seç. Sana uygun sesleri ve karışımları önerelim.';
  @override
  String get goalFallAsleep => 'Daha hızlı uykuya dalmak';
  @override
  String get goalStayAsleep => 'Daha uzun uyumak';
  @override
  String get goalBlockNoise => 'Gürültüyü engellemek';
  @override
  String get goalBaby => 'Bebeğimi sakinleştirmek';
  @override
  String get goalFocus => 'Odaklanmak ve dinlenmek';
  @override
  String get pickedForYou => 'Hedefin için seçildi';
  @override
  String get proName => 'Uyku Sesleri Pro';
  @override
  String get proTagline => 'Tüm sesler ve araçlar geceniz için hazır';
  @override
  String get proBenefitSounds => 'Yağmur, fırtına ve tren dahil 39 sesin hepsi';
  @override
  String get proBenefitMixer =>
      'Sesleri üst üste ekle, kendi karışımlarını kaydet';
  @override
  String get notifChannelBedtime => 'Uyku zamanı hatırlatıcısı';
  @override
  String get notifChannelBedtimeDesc => 'Uyku sesleriyle sakinleşmek için günlük hatırlatma';
  @override
  String get notifChannelTrial => 'Deneme hatırlatıcısı';
  @override
  String get notifChannelTrialDesc => 'Ücretsiz deneme bitmeden hatırlatma';
  @override
  String get notifChannelWake => 'Uyanma alarmı';
  @override
  String get notifChannelWakeDesc => 'Yavaşça yükselen nazik uyanma sesleri';
  @override
  String get proBenefitTimer => 'Yumuşakça kısılan uyku zamanlayıcısı';
  @override
  String get proBenefitAds => 'Tüm reklamları kaldır';
  @override
  String get planWeekly => 'Haftalık';
  @override
  String get planMonthly => 'Aylık';
  @override
  String get planYearly => 'Yıllık';
  @override
  String get planLifetime => 'Ömür boyu';
  @override
  String get bestValue => 'En avantajlı';
  @override
  String get oneTimePayment => 'Tek ödeme, sonsuza dek senin';
  @override
  String perWeekLabel(String p) => '$p / hafta';
  @override
  String perMonthLabel(String p) => '$p / ay';
  @override
  String perYearLabel(String p) => '$p / yıl';
  @override
  String equivWeek(String p) => 'Haftası sadece $p';
  @override
  String saveBadge(int n) => '%$n tasarruf';
  @override
  String trialLine(int n, String p) => '$n gün ücretsiz deneme, sonra yılda $p';
  @override
  String get trialReminder =>
      'Deneme bitmeden bir gün önce sana hatırlatacağız. İstediğin zaman mağaza ayarlarından iptal edebilirsin.';
  @override
  String ctaTrial(int n) => '$n gün ücretsiz denemeyi başlat';
  @override
  String get ctaContinue => 'Devam';
  @override
  String get ctaUnlock => 'Pro\'yu aç';
  @override
  String get restorePurchases => 'Satın alımları geri yükle';
  @override
  String get restoredOk => 'Pro geri yüklendi. Tekrar hoş geldin.';
  @override
  String get restoreNone => 'Bu hesap için önceki bir satın alım bulunamadı.';
  @override
  String get purchaseFailed => 'Satın alma tamamlanamadı. Lütfen tekrar dene.';
  @override
  String get offersUnavailable =>
      'Planlar şu an yüklenemiyor. Bağlantını kontrol edip tekrar dene.';
  @override
  String get tryAgain => 'Tekrar dene';
  @override
  String get closeLabel => 'Kapat';
  @override
  String welcomeRenewLine(String price) =>
      'İlk yıl indirimli. Sonra yıllık $price ile yenilenir, siz iptal edene kadar.';

  @override
  String get alarmLabel => 'Uyandırma alarmı';

  @override
  String get alarmSub => 'Seçtiğin saatte yumuşak sesler yavaşça yükselir';

  @override
  String get alarmTitle => 'Günaydın';

  @override
  String get alarmBody => 'Uyanış sesleriniz başlıyor';

  @override
  String get routinesHeader => 'Yatma rutinleri';

  @override
  String routineName(String id) => switch (id) {
    'wind_down' => 'Rahatlama',
    'nap' => 'Kısa şekerleme',
    'deep' => 'Derin uyku gecesi',
    _ => 'Bebek sakinleştirme',
  };

  @override
  String routineSub(int m) => 'Sesler + $m dk zamanlayıcı';

  @override
  String get routineReminderTip => 'Yatma vakti hatırlatıcısını kur';

  @override
  String get statsTitle => 'Uyku istatistikleri';

  @override
  String get statsWeek => 'Bu hafta';

  @override
  String get statsNights => 'Seslerle geçen geceler';

  @override
  String get statsAvg => 'Gece başına ortalama';

  @override
  String get statsEmpty =>
      'Henüz dinleme yok. Seslerle uyudukça haftanız dolar.';

  @override
  String get statsLocal => 'Yalnızca bu cihazda saklanır.';

  @override
  String statsDuration(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return "${h > 0 ? '$h sa ' : ''}$m dk";
  }

  @override
  String get soundTinRoofRain => 'Teneke Çatıda Yağmur';

  @override
  String get soundWindowRain => 'Camda Yağmur';

  @override
  String get soundSoftSurf => 'Hafif Dalgalar';

  @override
  String get soundMountainRiver => 'Dağ Nehri';

  @override
  String get soundSnowWind => 'Karlı Rüzgâr';

  @override
  String get soundCampfire => 'Kamp Ateşi';

  @override
  String get soundSpaceHum => 'Derin Uzay Uğultusu';

  @override
  String get soundShower => 'Duş';

  @override
  String get soundUnderwater => 'Su Altı';

  @override
  String get soundCaveDrips => 'Mağara Damlaları';

  @override
  String get autoRenewNote =>
      'Abonelikler, mağaza hesabı ayarlarından iptal etmediğin sürece otomatik yenilenir. Onayladığında ödeme mağaza hesabından tahsil edilir.';
  @override
  String get reasonSound => 'Bu ses Pro\'ya dahildir.';
  @override
  String get reasonMixer => 'Sesleri üst üste eklemek Pro\'ya dahildir.';
  @override
  String get reasonTimer => 'Uyku zamanlayıcısı Pro\'ya dahildir.';
  @override
  String get reasonSession =>
      'İlk gecen bitti. 39 sesin hepsini, karışımları ve uyku zamanlayıcısını aç.';
  @override
  String get offerTitle => 'Tek seferlik karşılama teklifi';
  @override
  String offerBody(int n) =>
      'Pro\'nun ilk yılında %$n indirim. Bu teklif yalnızca bir kez gösterilir.';
  @override
  String get offerCta => 'Teklifi al';
  @override
  String get offerDismiss => 'Hayır, teşekkürler';
  @override
  String get proActiveTitle => 'Pro\'n aktif';
  @override
  String get proActiveBody => 'Tüm sesler ve araçlar açık.';
  @override
  String get manageSubscription => 'Aboneliği yönet';
  @override
  String get trialReminderTitle => 'Deneme süren yarın bitiyor';
  @override
  String get trialReminderBody =>
      'Pro sana uymuyorsa istediğin zaman mağaza ayarlarından iptal edebilirsin.';
  @override
  String get layerSounds => 'Daha fazla ses ekle';
  @override
  String get proBadge => 'PRO';
  @override
  String get goPro => 'Pro\'ya geç';
  @override
  String curatedMixName(String id) => switch (id) {
    'curated_rainy_night' => 'Yağmurlu Gece',
    'curated_deep_sleep' => 'Derin Uyku',
    'curated_cozy_cabin' => 'Sıcak Kulübe',
    'curated_focus' => 'Odak',
    'curated_baby_calm' => 'Bebek Huzuru',
    'curated_night_train' => 'Gece Treni',
    'curated_forest_rain' => 'Orman Yağmuru',
    'curated_distant_storm' => 'Uzak Fırtına',
    _ => id,
  };
  @override
  String get soundDrizzle => 'Çisenti';
  @override
  String get soundMonsoonRain => 'Muson yağmuru';
  @override
  String get soundPorchRain => 'Verandada yağmur';
  @override
  String get soundRainGutter => 'Oluk yağmuru';
  @override
  String get soundRollingThunder => 'Gürleyen gök gürültüsü';
  @override
  String get soundApproachingStorm => 'Yaklaşan fırtına';
  @override
  String get soundHeavyStorm => 'Şiddetli fırtına';
  @override
  String get soundGentleSurf => 'Sakin dalgalar';
  @override
  String get soundDeepSwell => 'Derin dalga';
  @override
  String get soundStormySea => 'Fırtınalı deniz';
  @override
  String get soundBabblingCreek => 'Şırıl şırıl dere';
  @override
  String get soundSlowRiver => 'Yavaş nehir';
  @override
  String get soundFountain => 'Fıskiye';
  @override
  String get soundBreeze => 'Esinti';
  @override
  String get soundStormWind => 'Fırtına rüzgarı';
  @override
  String get soundCanyonWind => 'Kanyon rüzgarı';
  @override
  String get soundWinterWind => 'Kış rüzgarı';
  @override
  String get soundCracklingFire => 'Çıtırdayan ateş';
  @override
  String get soundEmbers => 'Kor';
  @override
  String get soundDeskFan => 'Masa vantilatörü';
  @override
  String get soundCeilingFan => 'Tavan vantilatörü';
  @override
  String get soundExhaustFan => 'Aspiratör';
  @override
  String get soundRainAndThunder => 'Yağmur ve gök gürültüsü';
  @override
  String get soundWindAndRain => 'Rüzgar ve yağmur';
  @override
  String get soundOceanWind => 'Okyanus rüzgarı';
  @override
  String get soundFireCrickets => 'Ateş ve cırcır böcekleri';
  @override
  String get soundRainCrickets => 'Yağmur ve cırcır böcekleri';
  @override
  String get soundStreamWind => 'Dere ve rüzgar';
  @override
  String get soundThunderOcean => 'Okyanusta gök gürültüsü';
  @override
  String get soundChimesBreeze => 'Esintide rüzgar çanları';
  @override
  String get soundWaterfallRain => 'Şelale ve yağmur';
  @override
  String get soundNightForest => 'Gece ormanı';
  @override
  String get soundRainFan => 'Vantilatör ve yağmur';
  @override
  String get soundTrainRain => 'Yağmurda tren';
  @override
  String get soundShushRain => 'Şşş ve yağmur';
  @override
  String get soundHeartbeatShush => 'Kalp atışı ve şşş';
  @override
  String get soundBrownRain => 'Kahverengi gürültü ve yağmur';
  @override
  String get soundPinkOcean => 'Pembe gürültü ve okyanus';
  @override
  String get soundAirplaneRain => 'Yağmurda uçak';
  @override
  String get soundCarRain => 'Yağmurda araba';
  @override
  String get soundWhiteFan => 'Beyaz gürültü ve vantilatör';
  @override
  String get soundBrownWind => 'Kahverengi gürültü ve rüzgar';
  @override
  String get soundPinkRain => 'Pembe gürültü ve yağmur';
  @override
  String get soundFireWind => 'Ateş ve rüzgar';
  @override
  String get soundStreamCrickets => 'Dere ve cırcır böcekleri';
  @override
  String get soundChimesRain => 'Yağmurda rüzgar çanları';
  @override
  String get soundCaveWind => 'Mağara damlaları ve rüzgar';
}
