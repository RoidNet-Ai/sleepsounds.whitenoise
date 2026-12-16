import 'strings.dart';

/// FR strings. Extends the English contract; every member is overridden
/// (checked by test/strings_test.dart), so nothing falls back to English.
class FrStrings extends EnStrings {
  @override
  String get appName => 'Sons pour Dormir';
  @override
  String get welcomeTitle => 'Endormez-vous plus vite';
  @override
  String get welcomeBody =>
      'Pluie apaisante, vagues, bruit blanc et plus encore, générés directement sur votre téléphone.';
  @override
  String get mixTitle => 'Mixez votre son idéal';
  @override
  String get mixBody =>
      'Superposez les sons et réglez chaque volume : pluie sur l’océan, tonnerre sur bruit brun. Enregistrez vos mix.';
  @override
  String get timerTitle => 'Minuterie avec fondu sonore';
  @override
  String get timerBody =>
      'Endormez-vous pendant que le son s’éteint doucement. Pas de silence brutal.';
  @override
  String get offlineTitle => 'Fonctionne entièrement hors ligne';
  @override
  String get offlineBody =>
      'Chaque son est généré sur votre appareil. Pas de streaming, aucun compte requis.';
  @override
  String get getStarted => 'Commencer';
  @override
  String get next => 'Suivant';
  @override
  String get skip => 'Passer';
  @override
  String get navSounds => 'Sons';
  @override
  String get navMixes => 'Mix';
  @override
  String get navSettings => 'Réglages';
  @override
  String get soundsTitle => 'Sons';
  @override
  String get searchHint => 'Rechercher un son';
  @override
  String get tapToPlay => 'Touchez pour écouter';
  @override
  String get preparing => 'Préparation...';
  @override
  String get catAll => 'Tous';
  @override
  String get catNoise => 'Bruits';
  @override
  String get catWater => 'Eau';
  @override
  String get catNature => 'Nature';
  @override
  String get catHome => 'Maison';
  @override
  String get catTravel => 'Voyage';
  @override
  String get catBaby => 'Bébé';
  @override
  String get babyVolumeNote =>
      'Pour les bébés : gardez le volume bas et le téléphone loin du berceau. Le site de l\'Académie américaine de pédiatrie (healthychildren.org) avertit que le bruit fort peut nuire à l\'audition des enfants.';
  @override
  String get soundBabyShush => 'Bruit de chut';
  @override
  String get soundBabyWomb => 'Battement in utero';
  @override
  String get soundBabyPink => 'Bruit rose doux';
  @override
  String get soundBabyFan => 'Ventilateur doux';
  @override
  String get soundWhiteNoise => 'Bruit blanc';
  @override
  String get soundPinkNoise => 'Bruit rose';
  @override
  String get soundBrownNoise => 'Bruit brun';
  @override
  String get soundRain => 'Pluie';
  @override
  String get soundHeavyRain => 'Pluie battante';
  @override
  String get soundThunderstorm => 'Orage';
  @override
  String get soundOcean => 'Vagues de l’océan';
  @override
  String get soundStream => 'Ruisseau';
  @override
  String get soundWaterfall => 'Cascade';
  @override
  String get soundWind => 'Vent';
  @override
  String get soundCrickets => 'Grillons de nuit';
  @override
  String get soundFireplace => 'Cheminée';
  @override
  String get soundBees => 'Abeilles';
  @override
  String get soundCatPurr => 'Ronron de chat';
  @override
  String get soundDawnBirds => 'Oiseaux de l\'aube';
  @override
  String get soundForestMorning => 'Matin en forêt';
  @override
  String get soundFrogsPond => 'Grenouilles d\'étang';
  @override
  String get soundHelicopter => 'Hélicoptère';
  @override
  String get soundLibrary => 'Bibliothèque';
  @override
  String get soundLoons => 'Plongeons';
  @override
  String get soundOwlNight => 'Hibou de nuit';
  @override
  String get soundRainTent => 'Pluie sur tente';
  @override
  String get soundRiverFlow => 'Écoulement de rivière';
  @override
  String get soundSeaWavesRocks => 'Vagues sur rochers';
  @override
  String get soundSeagulls => 'Mouettes';
  @override
  String get soundTibetanBowl => 'Bol tibétain';
  @override
  String get soundWhale => 'Chant de baleine';
  @override
  String get soundWindTrees => 'Vent dans les arbres';
  @override
  String get soundFan => 'Ventilateur';
  @override
  String get soundAirConditioner => 'Climatisation';
  @override
  String get soundHairDryer => 'Sèche-cheveux';
  @override
  String get soundAirplane => 'Cabine d’avion';
  @override
  String get soundCarRide => 'Trajet en voiture';
  @override
  String get bedtimeReminder => 'Rappel du coucher';
  @override
  String get reminderOff => 'Désactivé';
  @override
  String get reminderTitle => 'C’est l’heure de se détendre';
  @override
  String get reminderBody =>
      'Lancez vos sons pour dormir et laissez-vous glisser dans le sommeil.';
  @override
  String get reminderDenied =>
      'Les notifications sont désactivées. Autorisez-les dans les réglages du système pour recevoir des rappels.';
  @override
  String get soundGreenNoise => 'Bruit vert';
  @override
  String get soundRainLeaves => 'Pluie sur les feuilles';
  @override
  String get soundDistantThunder => 'Tonnerre lointain';
  @override
  String get soundBrook => 'Ruisseau qui murmure';
  @override
  String get soundWindChimes => 'Carillons éoliens';
  @override
  String get soundTrain => 'Train de nuit';
  @override
  String get soundWashingMachine => 'Machine à laver';
  @override
  String get soundHeartbeat => 'Battements de cœur';
  @override
  String get catFavorites => 'Favoris';
  @override
  String get nightClock => 'Horloge de nuit';
  @override
  String get customTimer => 'Perso';
  @override
  String get noFavorites =>
      'Appuyez longuement sur un son pour l’ajouter aux favoris.';
  @override
  String get noFavoritesTitle => 'Pas encore de sons favoris';
  @override
  String get noSearchResults => 'Aucun son ne correspond à votre recherche';
  @override
  String get soundLoadError =>
      'Impossible de préparer ce son. Veuillez réessayer.';
  @override
  String get tapToExit => 'Touchez pour quitter';
  @override
  String get nowPlaying => 'En lecture';
  @override
  String get mixer => 'Mixeur';
  @override
  String get pause => 'Pause';
  @override
  String get play => 'Lecture';
  @override
  String get stopAll => 'Tout arrêter';
  @override
  String get saveMix => 'Enregistrer le mix';
  @override
  String get mixSaved => 'Mix enregistré';
  @override
  String get nameYourMix => 'Donnez un nom à votre mix';
  @override
  String get save => 'Enregistrer';
  @override
  String get cancel => 'Annuler';
  @override
  String get sleepTimer => 'Minuterie de sommeil';
  @override
  String get timerOff => 'Désactivée';
  @override
  String timerMinutes(int m) => '$m min';
  @override
  String timerHours(int h) => '$h h';
  @override
  String get fadeOutNote => 'Le son s’atténue doucement à la fin';
  @override
  String timerEndsAt(String time) => 'Fondu à $time';
  @override
  String get mixesTitle => 'Mix';
  @override
  String get yourMixes => 'Vos mix';
  @override
  String get curatedMixes => 'Mix sélectionnés';
  @override
  String get noMixesYet => 'Aucun mix enregistré pour l’instant';
  @override
  String get noMixesHint =>
      'Lancez plusieurs sons ensemble, puis touchez « Enregistrer le mix » dans le lecteur.';
  @override
  String get deleteMix => 'Supprimer le mix';
  @override
  String get rewardedTitle => 'Ouvrez tous les sons ce soir';
  @override
  String get rewardedBody =>
      'Regardez une courte vidéo. Les 102 sons et le mixage s\'ouvrent pour 8 heures. Sans carte.';
  @override
  String get rewardedButton => 'Voir la vidéo';
  @override
  String get rewardedDone => 'C\'est fait. Tous les sons sont ouverts pour 8 heures.';
  @override
  String get rewardedFailed =>
      'La vidéo n\'est pas encore prête. Réessayez dans un moment.';
  @override
  String get rewardedActive => 'Tous les sons sont ouverts. Bonne nuit.';
  @override
  String get editLabel => 'Modifier';
  @override
  String get removeLabel => 'Retirer';
  @override
  String deleteMixConfirm(String name) =>
      'Supprimer "$name" ? Vos autres mixages restent.';
  @override
  String mixSoundsCount(int n) => '$n sons';
  @override
  String get settingsTitle => 'Réglages';
  @override
  String get generalSection => 'Général';
  @override
  String get languageLabel => 'Langue';
  @override
  String get themeLabel => 'Thème';
  @override
  String get themeSystem => 'Auto';
  @override
  String get themeLight => 'Clair';
  @override
  String get themeDark => 'Sombre';
  @override
  String get timerSection => 'Minuterie de sommeil';
  @override
  String get fadeDuration => 'Durée du fondu';
  @override
  String get fadeShort => '30 s';
  @override
  String get fadeMedium => '2 min';
  @override
  String get fadeLong => '5 min';
  @override
  String get keepPlayingNote =>
      'La lecture continue écran éteint. Utilisez la minuterie de sommeil pour l’arrêter automatiquement.';
  @override
  String get aboutSection => 'À propos';
  @override
  String get shareApp => 'Partager l’appli';
  @override
  String get shareText =>
      'Je m’endors avec ça : pluie, vagues, bruit blanc et plus, le tout hors ligne.\n';
  @override
  String get shareSubject => 'Sons pour Dormir';
  @override
  String get rateApp => 'Noter l’appli';
  @override
  String get feedback => 'Envoyer un avis';
  @override
  String get feedbackSubject => 'Avis sur Sons pour Dormir';
  @override
  String get privacyPolicy => 'Politique de confidentialité';
  @override
  String get adPrivacyOptions => 'Options de confidentialité des annonces';
  @override
  String get termsOfUse => 'Conditions d’utilisation';
  @override
  String get ourApps => 'Autres applis';
  @override
  String get aboutApp => 'À propos de cette appli';
  @override
  String get version => 'Version';
  @override
  String get aboutBody =>
      'Mélangez des sons d\'ambiance : les bruits colorés sont générés en temps réel sur votre appareil et les scènes d\'ambiance sont des enregistrements réels intégrés. Pas de streaming, 100 % hors ligne. Vos mixages et réglages restent sur votre appareil. Les publicités affichées sont fournies par Google AdMob.';
  @override
  String get soundCredits => 'Crédits sonores';
  @override
  String get resetApp => 'Réinitialiser les données';
  @override
  String get resetConfirm =>
      'Cela efface vos mix enregistrés et vos réglages. Les sons restent disponibles.';
  @override
  String get reset => 'Réinitialiser';
  @override
  String get pressBackAgainToExit => 'Appuyez encore sur Retour pour quitter';
  @override
  String get goalTitle => 'Qu’attendez-vous de vos nuits ?';
  @override
  String get goalBody =>
      'Choisissez-en un. Nous vous orienterons vers les sons et mix adaptés.';
  @override
  String get goalFallAsleep => 'M’endormir plus vite';
  @override
  String get goalStayAsleep => 'Dormir plus longtemps';
  @override
  String get goalBlockNoise => 'Masquer les bruits';
  @override
  String get goalBaby => 'Apaiser mon bébé';
  @override
  String get goalFocus => 'Me concentrer et me détendre';
  @override
  String get pickedForYou => 'Choisi pour votre objectif';
  @override
  String get proName => 'Sons pour Dormir Pro';
  @override
  String get proTagline => 'Tous les sons et outils prêts pour votre nuit';
  @override
  String get proBenefitSounds =>
      'Les 39 sons, dont la pluie, l’orage et le train';
  @override
  String get proBenefitMixer =>
      'Superposez les sons et enregistrez vos propres mix';
  @override
  String get notifChannelBedtime => 'Rappel du coucher';
  @override
  String get notifChannelBedtimeDesc => 'Rappel quotidien pour se détendre avec des sons de sommeil';
  @override
  String get notifChannelTrial => 'Rappel d’essai';
  @override
  String get notifChannelTrialDesc => 'Rappel avant la fin de l’essai gratuit';
  @override
  String get notifChannelWake => 'Alarme de réveil';
  @override
  String get notifChannelWakeDesc => 'Sons de réveil doux qui montent progressivement';
  @override
  String get proBenefitTimer => 'Minuterie de sommeil avec fondu en douceur';
  @override
  String get proBenefitAds => 'Supprimer toutes les publicités';
  @override
  String get planWeekly => 'Hebdomadaire';
  @override
  String get planMonthly => 'Mensuel';
  @override
  String get planYearly => 'Annuel';
  @override
  String get planLifetime => 'À vie';
  @override
  String get bestValue => 'Meilleur rapport';
  @override
  String get oneTimePayment => 'Un seul paiement, à vous pour toujours';
  @override
  String perWeekLabel(String p) => '$p / semaine';
  @override
  String perMonthLabel(String p) => '$p / mois';
  @override
  String perYearLabel(String p) => '$p / an';
  @override
  String equivWeek(String p) => 'Seulement $p par semaine';
  @override
  String saveBadge(int n) => 'Économisez $n %';
  @override
  String trialLine(int n, String p) =>
      '$n jours d’essai gratuit, puis $p par an';
  @override
  String get trialReminder =>
      'Nous vous rappellerons la veille de la fin de l’essai. Annulez à tout moment dans les réglages du store.';
  @override
  String ctaTrial(int n) => 'Commencer l’essai gratuit de $n jours';
  @override
  String get ctaContinue => 'Continuer';
  @override
  String get ctaUnlock => 'Débloquer Pro';
  @override
  String get restorePurchases => 'Restaurer les achats';
  @override
  String get restoredOk => 'Pro restauré. Content de vous revoir.';
  @override
  String get restoreNone => 'Aucun achat antérieur trouvé pour ce compte.';
  @override
  String get purchaseFailed => 'L’achat n’a pas abouti. Veuillez réessayer.';
  @override
  String get offersUnavailable =>
      'Les offres ne peuvent pas se charger pour le moment. Vérifiez votre connexion et réessayez.';
  @override
  String get tryAgain => 'Réessayer';
  @override
  String get closeLabel => 'Fermer';
  @override
  String welcomeRenewLine(String price) =>
      'Première année à prix réduit. Ensuite, renouvellement à $price par an jusqu’à résiliation.';

  @override
  String get alarmLabel => 'Alarme de réveil';

  @override
  String get alarmSub =>
      'À l’heure choisie, des sons doux montent progressivement';

  @override
  String get alarmTitle => 'Bonjour';

  @override
  String get alarmBody => 'Vos sons de réveil commencent';

  @override
  String get routinesHeader => 'Routines du coucher';

  @override
  String routineName(String id) => switch (id) {
    'wind_down' => 'Détente',
    'nap' => 'Sieste express',
    'deep' => 'Nuit de sommeil profond',
    _ => 'Apaiser bébé',
  };

  @override
  String routineSub(int m) => 'Sons + minuterie $m min';

  @override
  String get routineReminderTip => 'Régler le rappel du coucher';

  @override
  String get statsTitle => 'Statistiques de sommeil';

  @override
  String get statsWeek => 'Cette semaine';

  @override
  String get statsNights => 'Nuits avec des sons';

  @override
  String get statsAvg => 'Moyenne par nuit';

  @override
  String get statsEmpty =>
      'Rien d’écouté pour l’instant. Votre semaine se remplit quand vous dormez avec des sons.';

  @override
  String get statsLocal => 'Enregistré uniquement sur cet appareil.';

  @override
  String statsDuration(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return "${h > 0 ? '$h h ' : ''}$m min";
  }

  @override
  String get soundTinRoofRain => 'Pluie sur toit de tôle';

  @override
  String get soundWindowRain => 'Pluie sur la vitre';

  @override
  String get soundSoftSurf => 'Ressac doux';

  @override
  String get soundMountainRiver => 'Rivière de montagne';

  @override
  String get soundSnowWind => 'Vent de neige';

  @override
  String get soundCampfire => 'Feu de camp';

  @override
  String get soundSpaceHum => 'Bourdonnement spatial';

  @override
  String get soundShower => 'Douche';

  @override
  String get soundUnderwater => 'Sous l’eau';

  @override
  String get soundCaveDrips => 'Gouttes de grotte';

  @override
  String get autoRenewNote =>
      'Les abonnements se renouvellent automatiquement jusqu’à leur annulation dans les réglages de votre compte store. Le paiement est débité sur votre compte store à la confirmation.';
  @override
  String get reasonSound => 'Ce son fait partie de Pro.';
  @override
  String get reasonMixer => 'Superposer les sons fait partie de Pro.';
  @override
  String get reasonTimer => 'La minuterie de sommeil fait partie de Pro.';
  @override
  String get reasonSession =>
      'Votre première nuit est terminée. Débloquez les 39 sons, les mix et la minuterie de sommeil.';
  @override
  String get offerTitle => 'Une offre de bienvenue, une seule fois';
  @override
  String offerBody(int n) =>
      '$n % de réduction sur votre première année de Pro. Cette offre n’apparaît qu’une fois.';
  @override
  String get offerCta => 'Profiter de l’offre';
  @override
  String get offerDismiss => 'Non merci';
  @override
  String get proActiveTitle => 'Vous avez Pro';
  @override
  String get proActiveBody => 'Tous les sons et outils sont débloqués.';
  @override
  String get manageSubscription => 'Gérer l’abonnement';
  @override
  String get trialReminderTitle => 'Votre essai se termine demain';
  @override
  String get trialReminderBody =>
      'Si Pro ne vous convient pas, annulez à tout moment dans les réglages du store.';
  @override
  String get layerSounds => 'Superposer d’autres sons';
  @override
  String get proBadge => 'PRO';
  @override
  String get goPro => 'Passer à Pro';
  @override
  String curatedMixName(String id) => switch (id) {
    'curated_rainy_night' => 'Nuit pluvieuse',
    'curated_deep_sleep' => 'Sommeil profond',
    'curated_cozy_cabin' => 'Chalet douillet',
    'curated_focus' => 'Concentration',
    'curated_baby_calm' => 'Calme bébé',
    'curated_night_train' => 'Train de nuit',
    'curated_forest_rain' => 'Pluie en forêt',
    'curated_distant_storm' => 'Orage lointain',
    _ => id,
  };
  @override
  String get soundDrizzle => 'Bruine';
  @override
  String get soundMonsoonRain => 'Pluie de mousson';
  @override
  String get soundPorchRain => 'Pluie sur le porche';
  @override
  String get soundRainGutter => 'Pluie dans la gouttière';
  @override
  String get soundRollingThunder => 'Tonnerre grondant';
  @override
  String get soundApproachingStorm => 'Orage approchant';
  @override
  String get soundHeavyStorm => 'Fort orage';
  @override
  String get soundGentleSurf => 'Doux ressac';
  @override
  String get soundDeepSwell => 'Houle profonde';
  @override
  String get soundStormySea => 'Mer agitée';
  @override
  String get soundBabblingCreek => 'Ruisseau babillard';
  @override
  String get soundSlowRiver => 'Rivière lente';
  @override
  String get soundFountain => 'Fontaine';
  @override
  String get soundBreeze => 'Brise légère';
  @override
  String get soundStormWind => 'Vent de tempête';
  @override
  String get soundCanyonWind => 'Vent du canyon';
  @override
  String get soundWinterWind => 'Vent d\'hiver';
  @override
  String get soundCracklingFire => 'Feu crépitant';
  @override
  String get soundEmbers => 'Braises';
  @override
  String get soundDeskFan => 'Ventilateur de bureau';
  @override
  String get soundCeilingFan => 'Ventilateur de plafond';
  @override
  String get soundExhaustFan => 'Ventilateur d\'extraction';
  @override
  String get soundRainAndThunder => 'Pluie et tonnerre';
  @override
  String get soundWindAndRain => 'Vent et pluie';
  @override
  String get soundOceanWind => 'Vent de l\'océan';
  @override
  String get soundFireCrickets => 'Feu et grillons';
  @override
  String get soundRainCrickets => 'Pluie et grillons';
  @override
  String get soundStreamWind => 'Ruisseau et vent';
  @override
  String get soundThunderOcean => 'Tonnerre sur l\'océan';
  @override
  String get soundChimesBreeze => 'Carillons dans la brise';
  @override
  String get soundWaterfallRain => 'Cascade et pluie';
  @override
  String get soundNightForest => 'Forêt de nuit';
  @override
  String get soundRainFan => 'Pluie avec ventilateur';
  @override
  String get soundTrainRain => 'Train sous la pluie';
  @override
  String get soundShushRain => 'Chut et pluie';
  @override
  String get soundHeartbeatShush => 'Battement et chut';
  @override
  String get soundBrownRain => 'Bruit brun et pluie';
  @override
  String get soundPinkOcean => 'Bruit rose et océan';
  @override
  String get soundAirplaneRain => 'Avion sous la pluie';
  @override
  String get soundCarRain => 'Voiture sous la pluie';
  @override
  String get soundWhiteFan => 'Bruit blanc et ventilateur';
  @override
  String get soundBrownWind => 'Bruit brun et vent';
  @override
  String get soundPinkRain => 'Bruit rose et pluie';
  @override
  String get soundFireWind => 'Feu et vent';
  @override
  String get soundStreamCrickets => 'Ruisseau et grillons';
  @override
  String get soundChimesRain => 'Carillons sous la pluie';
  @override
  String get soundCaveWind => 'Gouttes de grotte et vent';
}
