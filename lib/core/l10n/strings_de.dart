import 'strings.dart';

/// DE strings. Extends the English contract; every member is overridden
/// (checked by test/strings_test.dart), so nothing falls back to English.
class DeStrings extends EnStrings {
  @override
  String get appName => 'Schlafsounds: Weißes Rauschen';
  @override
  String get welcomeTitle => 'Schneller einschlafen';
  @override
  String get welcomeBody =>
      'Beruhigender Regen, Meeresrauschen, weißes Rauschen und mehr, direkt auf deinem Handy erzeugt.';
  @override
  String get mixTitle => 'Mische deinen perfekten Klang';
  @override
  String get mixBody =>
      'Schichte Geräusche und stelle jede Lautstärke ein: Regen über dem Meer, Donner über braunem Rauschen. Speichere deine Mixe.';
  @override
  String get timerTitle => 'Schlaftimer mit Ausblenden';
  @override
  String get timerBody =>
      'Schlaf ein, während der Klang sanft leiser wird. Keine plötzliche Stille.';
  @override
  String get offlineTitle => 'Funktioniert komplett offline';
  @override
  String get offlineBody =>
      'Jedes Geräusch wird auf deinem Gerät erzeugt. Kein Streaming, kein Konto nötig.';
  @override
  String get getStarted => 'Los geht\'s';
  @override
  String get next => 'Weiter';
  @override
  String get skip => 'Überspringen';
  @override
  String get navSounds => 'Sounds';
  @override
  String get navMixes => 'Mixe';
  @override
  String get navSettings => 'Einstellungen';
  @override
  String get soundsTitle => 'Sounds';
  @override
  String get searchHint => 'Sounds suchen';
  @override
  String get tapToPlay => 'Zum Abspielen tippen';
  @override
  String get preparing => 'Wird vorbereitet...';
  @override
  String get catAll => 'Alle';
  @override
  String get catNoise => 'Rauschen';
  @override
  String get catWater => 'Wasser';
  @override
  String get catNature => 'Natur';
  @override
  String get catHome => 'Zuhause';
  @override
  String get catTravel => 'Unterwegs';
  @override
  String get catBaby => 'Baby';
  @override
  String get babyVolumeNote =>
      'Für Babys: Lautstärke niedrig halten und das Telefon weit vom Kinderbett entfernt aufstellen. Die Website der American Academy of Pediatrics (healthychildren.org) warnt, dass lauter Lärm das Gehör von Kindern schädigen kann.';
  @override
  String get soundBabyShush => 'Schhh-Geräusch';
  @override
  String get soundBabyWomb => 'Herzschlag im Mutterleib';
  @override
  String get soundBabyPink => 'Sanftes Rosa-Rauschen';
  @override
  String get soundBabyFan => 'Leiser Ventilator';
  @override
  String get soundWhiteNoise => 'Weißes Rauschen';
  @override
  String get soundPinkNoise => 'Rosa Rauschen';
  @override
  String get soundBrownNoise => 'Braunes Rauschen';
  @override
  String get soundRain => 'Regen';
  @override
  String get soundHeavyRain => 'Starkregen';
  @override
  String get soundThunderstorm => 'Gewitter';
  @override
  String get soundOcean => 'Meeresrauschen';
  @override
  String get soundStream => 'Flusslauf';
  @override
  String get soundWaterfall => 'Wasserfall';
  @override
  String get soundWind => 'Wind';
  @override
  String get soundCrickets => 'Nachtgrillen';
  @override
  String get soundFireplace => 'Kaminfeuer';
  @override
  String get soundBees => 'Bienen';
  @override
  String get soundCatPurr => 'Katzenschnurren';
  @override
  String get soundDawnBirds => 'Vögel im Morgengrauen';
  @override
  String get soundForestMorning => 'Waldmorgen';
  @override
  String get soundFrogsPond => 'Teichfrösche';
  @override
  String get soundHelicopter => 'Hubschrauber';
  @override
  String get soundLibrary => 'Bibliothek';
  @override
  String get soundLoons => 'Seetaucher';
  @override
  String get soundOwlNight => 'Nachteule';
  @override
  String get soundRainTent => 'Regen aufs Zelt';
  @override
  String get soundRiverFlow => 'Fließender Fluss';
  @override
  String get soundSeaWavesRocks => 'Wellen auf Felsen';
  @override
  String get soundSeagulls => 'Möwen';
  @override
  String get soundTibetanBowl => 'Klangschale';
  @override
  String get soundWhale => 'Walgesang';
  @override
  String get soundWindTrees => 'Wind in Bäumen';
  @override
  String get soundFan => 'Ventilator';
  @override
  String get soundAirConditioner => 'Klimaanlage';
  @override
  String get soundHairDryer => 'Föhn';
  @override
  String get soundAirplane => 'Flugzeugkabine';
  @override
  String get soundCarRide => 'Autofahrt';
  @override
  String get bedtimeReminder => 'Schlafenszeit-Erinnerung';
  @override
  String get reminderOff => 'Aus';
  @override
  String get reminderTitle => 'Zeit zum Runterkommen';
  @override
  String get reminderBody => 'Starte deine Schlafsounds und schlaf ein.';
  @override
  String get reminderDenied =>
      'Benachrichtigungen sind aus. Erlaube sie in den Systemeinstellungen, um Erinnerungen zu erhalten.';
  @override
  String get soundGreenNoise => 'Grünes Rauschen';
  @override
  String get soundRainLeaves => 'Regen auf Blättern';
  @override
  String get soundDistantThunder => 'Fernes Donnern';
  @override
  String get soundBrook => 'Plätschernder Bach';
  @override
  String get soundWindChimes => 'Windspiel';
  @override
  String get soundTrain => 'Nachtzug';
  @override
  String get soundWashingMachine => 'Waschmaschine';
  @override
  String get soundHeartbeat => 'Herzschlag';
  @override
  String get catFavorites => 'Favoriten';
  @override
  String get nightClock => 'Nachtuhr';
  @override
  String get customTimer => 'Eigene';
  @override
  String get noFavorites =>
      'Halte einen Sound gedrückt, um ihn zu den Favoriten hinzuzufügen.';
  @override
  String get noFavoritesTitle => 'Noch keine Lieblingsklänge';
  @override
  String get noSearchResults => 'Keine Klänge für deine Suche gefunden';
  @override
  String get soundLoadError =>
      'Dieser Klang konnte nicht vorbereitet werden. Bitte versuche es erneut.';
  @override
  String get tapToExit => 'Zum Beenden tippen';
  @override
  String get nowPlaying => 'Aktuelle Wiedergabe';
  @override
  String get mixer => 'Mixer';
  @override
  String get pause => 'Pause';
  @override
  String get play => 'Abspielen';
  @override
  String get stopAll => 'Alle stoppen';
  @override
  String get saveMix => 'Mix speichern';
  @override
  String get mixSaved => 'Mix gespeichert';
  @override
  String get nameYourMix => 'Gib deinem Mix einen Namen';
  @override
  String get save => 'Speichern';
  @override
  String get cancel => 'Abbrechen';
  @override
  String get sleepTimer => 'Schlaftimer';
  @override
  String get timerOff => 'Aus';
  @override
  String timerMinutes(int m) => '$m Min.';
  @override
  String timerHours(int h) => '$h Std.';
  @override
  String get fadeOutNote => 'Der Klang wird am Ende sanft ausgeblendet';
  @override
  String timerEndsAt(String time) => 'Wird um $time ausgeblendet';
  @override
  String get mixesTitle => 'Mixe';
  @override
  String get yourMixes => 'Deine Mixe';
  @override
  String get curatedMixes => 'Ausgewählte Mixe';
  @override
  String get noMixesYet => 'Noch keine gespeicherten Mixe';
  @override
  String get noMixesHint =>
      'Spiele ein paar Sounds zusammen ab und tippe dann im Player auf „Mix speichern“.';
  @override
  String get deleteMix => 'Mix löschen';
  @override
  String get rewardedTitle => 'Alle Klänge heute Nacht öffnen';
  @override
  String get rewardedBody =>
      'Sieh ein kurzes Video. Alle 102 Klänge und das Mischen öffnen für 8 Stunden. Keine Karte nötig.';
  @override
  String get rewardedButton => 'Video ansehen';
  @override
  String get rewardedDone => 'Fertig. Alle Klänge sind 8 Stunden offen.';
  @override
  String get rewardedFailed =>
      'Das Video ist noch nicht bereit. Versuch es gleich noch einmal.';
  @override
  String get rewardedActive => 'Alle Klänge sind jetzt offen. Gute Nacht.';
  @override
  String get editLabel => 'Bearbeiten';
  @override
  String get removeLabel => 'Entfernen';
  @override
  String deleteMixConfirm(String name) =>
      '"$name" löschen? Deine anderen Mixe bleiben.';
  @override
  String mixSoundsCount(int n) => '$n Sounds';
  @override
  String get settingsTitle => 'Einstellungen';
  @override
  String get generalSection => 'Allgemein';
  @override
  String get languageLabel => 'Sprache';
  @override
  String get themeLabel => 'Design';
  @override
  String get themeSystem => 'Auto';
  @override
  String get themeLight => 'Hell';
  @override
  String get themeDark => 'Dunkel';
  @override
  String get timerSection => 'Schlaftimer';
  @override
  String get fadeDuration => 'Dauer des Ausblendens';
  @override
  String get fadeShort => '30 Sek.';
  @override
  String get fadeMedium => '2 Min.';
  @override
  String get fadeLong => '5 Min.';
  @override
  String get keepPlayingNote =>
      'Die Wiedergabe läuft bei ausgeschaltetem Bildschirm weiter. Mit dem Schlaftimer stoppt sie automatisch.';
  @override
  String get aboutSection => 'Über';
  @override
  String get shareApp => 'App teilen';
  @override
  String get shareText =>
      'Dazu schlafe ich ein: Regen, Meeresrauschen, weißes Rauschen und mehr, alles offline.\n';
  @override
  String get shareSubject => 'Schlafsounds: Weißes Rauschen';
  @override
  String get rateApp => 'App bewerten';
  @override
  String get feedback => 'Feedback senden';
  @override
  String get feedbackSubject => 'Schlafsounds Feedback';
  @override
  String get privacyPolicy => 'Datenschutzerklärung';
  @override
  String get adPrivacyOptions => 'Datenschutzoptionen für Werbung';
  @override
  String get termsOfUse => 'Nutzungsbedingungen';
  @override
  String get ourApps => 'Weitere Apps';
  @override
  String get aboutApp => 'Über diese App';
  @override
  String get version => 'Version';
  @override
  String get aboutBody =>
      'Mische Umgebungsgeräusche: Rauschfarben werden in Echtzeit auf deinem Gerät erzeugt, und Klanglandschaften sind mitgelieferte echte Aufnahmen. Kein Streaming, komplett offline. Deine Mixe und Einstellungen bleiben auf deinem Gerät. Gezeigte Werbung wird von Google AdMob bereitgestellt.';
  @override
  String get soundCredits => 'Audioquellen';
  @override
  String get resetApp => 'App-Daten zurücksetzen';
  @override
  String get resetConfirm =>
      'Damit werden deine gespeicherten Mixe und Einstellungen gelöscht. Die Sounds bleiben verfügbar.';
  @override
  String get reset => 'Zurücksetzen';
  @override
  String get pressBackAgainToExit =>
      'Drücke noch einmal Zurück, um die App zu beenden';
  @override
  String get goalTitle => 'Was wünschst du dir für deine Nächte?';
  @override
  String get goalBody => 'Wähle eins. Wir zeigen dir passende Sounds und Mixe.';
  @override
  String get goalFallAsleep => 'Schneller einschlafen';
  @override
  String get goalStayAsleep => 'Länger durchschlafen';
  @override
  String get goalBlockNoise => 'Geräusche ausblenden';
  @override
  String get goalBaby => 'Mein Baby beruhigen';
  @override
  String get goalFocus => 'Fokussieren und entspannen';
  @override
  String get pickedForYou => 'Passend zu deinem Ziel';
  @override
  String get proName => 'Schlafsounds Pro';
  @override
  String get proTagline => 'Alle Sounds und Tools bereit für deine Nacht';
  @override
  String get proBenefitSounds =>
      'Alle 39 Sounds, darunter Regen, Gewitter und Zug';
  @override
  String get proBenefitMixer => 'Sounds schichten und eigene Mixe speichern';
  @override
  String get notifChannelBedtime => 'Schlafenszeit-Erinnerung';
  @override
  String get notifChannelBedtimeDesc => 'Tägliche Erinnerung zum Entspannen mit Schlafgeräuschen';
  @override
  String get notifChannelTrial => 'Testzeitraum-Erinnerung';
  @override
  String get notifChannelTrialDesc => 'Erinnerung vor dem Ende der kostenlosen Testphase';
  @override
  String get notifChannelWake => 'Weckalarm';
  @override
  String get notifChannelWakeDesc => 'Sanfte Wecktöne, die langsam lauter werden';
  @override
  String get proBenefitTimer => 'Schlaftimer mit sanftem Ausblenden';
  @override
  String get proBenefitAds => 'Gesamte Werbung entfernen';
  @override
  String get planWeekly => 'Wöchentlich';
  @override
  String get planMonthly => 'Monatlich';
  @override
  String get planYearly => 'Jährlich';
  @override
  String get planLifetime => 'Lebenslang';
  @override
  String get bestValue => 'Bestes Angebot';
  @override
  String get oneTimePayment => 'Einmal zahlen, für immer behalten';
  @override
  String perWeekLabel(String p) => '$p / Woche';
  @override
  String perMonthLabel(String p) => '$p / Monat';
  @override
  String perYearLabel(String p) => '$p / Jahr';
  @override
  String equivWeek(String p) => 'Nur $p pro Woche';
  @override
  String saveBadge(int n) => '$n % sparen';
  @override
  String trialLine(int n, String p) =>
      '$n Tage kostenlos testen, danach $p pro Jahr';
  @override
  String get trialReminder =>
      'Wir erinnern dich einen Tag vor Ende der Testphase. Jederzeit in den Store-Einstellungen kündbar.';
  @override
  String ctaTrial(int n) => '$n Tage kostenlos testen';
  @override
  String get ctaContinue => 'Weiter';
  @override
  String get ctaUnlock => 'Pro freischalten';
  @override
  String get restorePurchases => 'Käufe wiederherstellen';
  @override
  String get restoredOk => 'Pro wiederhergestellt. Willkommen zurück.';
  @override
  String get restoreNone =>
      'Für dieses Konto wurde kein früherer Kauf gefunden.';
  @override
  String get purchaseFailed =>
      'Der Kauf ist nicht zustande gekommen. Bitte versuche es erneut.';
  @override
  String get offersUnavailable =>
      'Die Tarife können gerade nicht geladen werden. Prüfe deine Verbindung und versuche es erneut.';
  @override
  String get tryAgain => 'Erneut versuchen';
  @override
  String get closeLabel => 'Schließen';
  @override
  String welcomeRenewLine(String price) =>
      'Das erste Jahr ist vergünstigt. Danach verlängert sich das Abo für $price pro Jahr, bis du kündigst.';

  @override
  String get alarmLabel => 'Weckalarm';

  @override
  String get alarmSub => 'Zur Weckzeit werden sanfte Sounds langsam lauter';

  @override
  String get alarmTitle => 'Guten Morgen';

  @override
  String get alarmBody => 'Deine Weck-Sounds beginnen';

  @override
  String get routinesHeader => 'Schlafroutinen';

  @override
  String routineName(String id) => switch (id) {
    'wind_down' => 'Runterkommen',
    'nap' => 'Power-Nap',
    'deep' => 'Tiefschlafnacht',
    _ => 'Baby beruhigen',
  };

  @override
  String routineSub(int m) => 'Sounds + $m Min. Timer';

  @override
  String get routineReminderTip => 'Schlafenszeit-Erinnerung setzen';

  @override
  String get statsTitle => 'Schlafstatistik';

  @override
  String get statsWeek => 'Diese Woche';

  @override
  String get statsNights => 'Nächte mit Sounds';

  @override
  String get statsAvg => 'Durchschnitt pro Nacht';

  @override
  String get statsEmpty =>
      'Noch nichts gehört. Deine Woche füllt sich, sobald du mit Sounds schläfst.';

  @override
  String get statsLocal => 'Nur auf diesem Gerät gespeichert.';

  @override
  String statsDuration(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return "${h > 0 ? '$h Std. ' : ''}$m Min.";
  }

  @override
  String get soundTinRoofRain => 'Regen auf Blechdach';

  @override
  String get soundWindowRain => 'Regen am Fenster';

  @override
  String get soundSoftSurf => 'Sanfte Brandung';

  @override
  String get soundMountainRiver => 'Bergfluss';

  @override
  String get soundSnowWind => 'Schneewind';

  @override
  String get soundCampfire => 'Lagerfeuer';

  @override
  String get soundSpaceHum => 'Weltraumbrummen';

  @override
  String get soundShower => 'Dusche';

  @override
  String get soundUnderwater => 'Unterwasser';

  @override
  String get soundCaveDrips => 'Tropfsteinhöhle';

  @override
  String get autoRenewNote =>
      'Abos verlängern sich automatisch, bis du sie in den Einstellungen deines Store-Kontos kündigst. Die Zahlung wird bei Bestätigung deinem Store-Konto belastet.';
  @override
  String get reasonSound => 'Dieser Sound gehört zu Pro.';
  @override
  String get reasonMixer => 'Sounds zu schichten gehört zu Pro.';
  @override
  String get reasonTimer => 'Der Schlaftimer gehört zu Pro.';
  @override
  String get reasonSession =>
      'Das war deine erste Nacht. Schalte alle 39 Sounds, Mixe und den Schlaftimer frei.';
  @override
  String get offerTitle => 'Ein Willkommensangebot, einmalig';
  @override
  String offerBody(int n) =>
      '$n % Rabatt auf dein erstes Pro-Jahr. Dieses Angebot wird nur einmal angezeigt.';
  @override
  String get offerCta => 'Angebot sichern';
  @override
  String get offerDismiss => 'Nein danke';
  @override
  String get proActiveTitle => 'Du hast Pro';
  @override
  String get proActiveBody => 'Alle Sounds und Tools sind freigeschaltet.';
  @override
  String get manageSubscription => 'Abo verwalten';
  @override
  String get trialReminderTitle => 'Deine Testphase endet morgen';
  @override
  String get trialReminderBody =>
      'Wenn Pro nichts für dich ist, kündige jederzeit in den Store-Einstellungen.';
  @override
  String get layerSounds => 'Weitere Sounds schichten';
  @override
  String get proBadge => 'PRO';
  @override
  String get goPro => 'Pro holen';
  @override
  String curatedMixName(String id) => switch (id) {
    'curated_rainy_night' => 'Regennacht',
    'curated_deep_sleep' => 'Tiefschlaf',
    'curated_cozy_cabin' => 'Gemütliche Hütte',
    'curated_focus' => 'Fokus',
    'curated_baby_calm' => 'Babyruhe',
    'curated_night_train' => 'Nachtzug',
    'curated_forest_rain' => 'Waldregen',
    'curated_distant_storm' => 'Fernes Gewitter',
    _ => id,
  };
  @override
  String get soundDrizzle => 'Nieselregen';
  @override
  String get soundMonsoonRain => 'Monsunregen';
  @override
  String get soundPorchRain => 'Regen auf der Veranda';
  @override
  String get soundRainGutter => 'Regen in der Dachrinne';
  @override
  String get soundRollingThunder => 'Rollender Donner';
  @override
  String get soundApproachingStorm => 'Aufziehender Sturm';
  @override
  String get soundHeavyStorm => 'Schwerer Sturm';
  @override
  String get soundGentleSurf => 'Sanfte Brandung';
  @override
  String get soundDeepSwell => 'Tiefe Dünung';
  @override
  String get soundStormySea => 'Stürmische See';
  @override
  String get soundBabblingCreek => 'Plätschernder Bach';
  @override
  String get soundSlowRiver => 'Langsamer Fluss';
  @override
  String get soundFountain => 'Springbrunnen';
  @override
  String get soundBreeze => 'Brise';
  @override
  String get soundStormWind => 'Sturmwind';
  @override
  String get soundCanyonWind => 'Schluchtwind';
  @override
  String get soundWinterWind => 'Winterwind';
  @override
  String get soundCracklingFire => 'Knisterndes Feuer';
  @override
  String get soundEmbers => 'Glut';
  @override
  String get soundDeskFan => 'Tischventilator';
  @override
  String get soundCeilingFan => 'Deckenventilator';
  @override
  String get soundExhaustFan => 'Abluftventilator';
  @override
  String get soundRainAndThunder => 'Regen und Donner';
  @override
  String get soundWindAndRain => 'Wind und Regen';
  @override
  String get soundOceanWind => 'Meereswind';
  @override
  String get soundFireCrickets => 'Feuer und Grillen';
  @override
  String get soundRainCrickets => 'Regen und Grillen';
  @override
  String get soundStreamWind => 'Bach und Wind';
  @override
  String get soundThunderOcean => 'Donner über dem Meer';
  @override
  String get soundChimesBreeze => 'Glockenspiel in der Brise';
  @override
  String get soundWaterfallRain => 'Wasserfall und Regen';
  @override
  String get soundNightForest => 'Nachtwald';
  @override
  String get soundRainFan => 'Regen mit Ventilator';
  @override
  String get soundTrainRain => 'Zug im Regen';
  @override
  String get soundShushRain => 'Schhh und Regen';
  @override
  String get soundHeartbeatShush => 'Herzschlag und Schhh';
  @override
  String get soundBrownRain => 'Braunes Rauschen und Regen';
  @override
  String get soundPinkOcean => 'Rosa Rauschen und Meer';
  @override
  String get soundAirplaneRain => 'Flugzeug im Regen';
  @override
  String get soundCarRain => 'Autofahrt im Regen';
  @override
  String get soundWhiteFan => 'Weißes Rauschen und Ventilator';
  @override
  String get soundBrownWind => 'Braunes Rauschen und Wind';
  @override
  String get soundPinkRain => 'Rosa Rauschen und Regen';
  @override
  String get soundFireWind => 'Feuer und Wind';
  @override
  String get soundStreamCrickets => 'Bach und Grillen';
  @override
  String get soundChimesRain => 'Glockenspiel im Regen';
  @override
  String get soundCaveWind => 'Höhlentropfen und Wind';
}
