import 'strings.dart';

/// ES strings. Extends the English contract; every member is overridden
/// (checked by test/strings_test.dart), so nothing falls back to English.
class EsStrings extends EnStrings {
  @override
  String get appName => 'Sonidos para Dormir';
  @override
  String get welcomeTitle => 'Duérmete más rápido';
  @override
  String get welcomeBody =>
      'Lluvia relajante, olas del mar, ruido blanco y más, generados en tu propio teléfono.';
  @override
  String get mixTitle => 'Mezcla tu sonido perfecto';
  @override
  String get mixBody =>
      'Combina sonidos y ajusta cada volumen: lluvia sobre el mar, truenos sobre ruido marrón. Guarda tus mezclas.';
  @override
  String get timerTitle => 'Temporizador con desvanecimiento';
  @override
  String get timerBody =>
      'Duérmete mientras el sonido se apaga poco a poco. Sin silencios bruscos.';
  @override
  String get offlineTitle => 'Funciona sin conexión';
  @override
  String get offlineBody =>
      'Cada sonido se genera en tu dispositivo. Sin streaming y sin cuenta.';
  @override
  String get getStarted => 'Empezar';
  @override
  String get next => 'Siguiente';
  @override
  String get skip => 'Omitir';
  @override
  String get navSounds => 'Sonidos';
  @override
  String get navMixes => 'Mezclas';
  @override
  String get navSettings => 'Ajustes';
  @override
  String get soundsTitle => 'Sonidos';
  @override
  String get searchHint => 'Buscar sonidos';
  @override
  String get tapToPlay => 'Toca para reproducir';
  @override
  String get preparing => 'Preparando...';
  @override
  String get catAll => 'Todos';
  @override
  String get catNoise => 'Ruido';
  @override
  String get catWater => 'Agua';
  @override
  String get catNature => 'Naturaleza';
  @override
  String get catHome => 'Hogar';
  @override
  String get catTravel => 'Viaje';
  @override
  String get catBaby => 'Bebé';
  @override
  String get babyVolumeNote =>
      'Para bebés: mantén el volumen bajo y el teléfono lejos de la cuna. El sitio de la Academia Americana de Pediatría (healthychildren.org) advierte que el ruido fuerte puede dañar el oído de los niños.';
  @override
  String get soundBabyShush => 'Sonido de shhh';
  @override
  String get soundBabyWomb => 'Latido del vientre';
  @override
  String get soundBabyPink => 'Ruido rosa suave';
  @override
  String get soundBabyFan => 'Ventilador suave';
  @override
  String get soundWhiteNoise => 'Ruido blanco';
  @override
  String get soundPinkNoise => 'Ruido rosa';
  @override
  String get soundBrownNoise => 'Ruido marrón';
  @override
  String get soundRain => 'Lluvia';
  @override
  String get soundHeavyRain => 'Lluvia intensa';
  @override
  String get soundThunderstorm => 'Tormenta';
  @override
  String get soundOcean => 'Olas del mar';
  @override
  String get soundStream => 'Arroyo del río';
  @override
  String get soundWaterfall => 'Cascada';
  @override
  String get soundWind => 'Viento';
  @override
  String get soundCrickets => 'Grillos nocturnos';
  @override
  String get soundFireplace => 'Chimenea';
  @override
  String get soundBees => 'Abejas';
  @override
  String get soundCatPurr => 'Ronroneo de gato';
  @override
  String get soundDawnBirds => 'Aves del amanecer';
  @override
  String get soundForestMorning => 'Mañana en el bosque';
  @override
  String get soundFrogsPond => 'Ranas de estanque';
  @override
  String get soundHelicopter => 'Helicóptero';
  @override
  String get soundLibrary => 'Biblioteca';
  @override
  String get soundLoons => 'Colimbos';
  @override
  String get soundOwlNight => 'Búho nocturno';
  @override
  String get soundRainTent => 'Lluvia sobre tienda';
  @override
  String get soundRiverFlow => 'Flujo del río';
  @override
  String get soundSeaWavesRocks => 'Olas en rocas';
  @override
  String get soundSeagulls => 'Gaviotas';
  @override
  String get soundTibetanBowl => 'Cuenco tibetano';
  @override
  String get soundWhale => 'Canto de ballena';
  @override
  String get soundWindTrees => 'Viento en árboles';
  @override
  String get soundFan => 'Ventilador';
  @override
  String get soundAirConditioner => 'Aire acondicionado';
  @override
  String get soundHairDryer => 'Secador de pelo';
  @override
  String get soundAirplane => 'Cabina de avión';
  @override
  String get soundCarRide => 'Viaje en coche';
  @override
  String get bedtimeReminder => 'Recordatorio para dormir';
  @override
  String get reminderOff => 'Desactivado';
  @override
  String get reminderTitle => 'Hora de relajarse';
  @override
  String get reminderBody => 'Pon tus sonidos para dormir y quédate dormido.';
  @override
  String get reminderDenied =>
      'Las notificaciones están desactivadas. Actívalas en los ajustes del sistema para recibir recordatorios.';
  @override
  String get soundGreenNoise => 'Ruido verde';
  @override
  String get soundRainLeaves => 'Lluvia sobre las hojas';
  @override
  String get soundDistantThunder => 'Truenos lejanos';
  @override
  String get soundBrook => 'Arroyo burbujeante';
  @override
  String get soundWindChimes => 'Campanillas de viento';
  @override
  String get soundTrain => 'Tren nocturno';
  @override
  String get soundWashingMachine => 'Lavadora';
  @override
  String get soundHeartbeat => 'Latidos del corazón';
  @override
  String get catFavorites => 'Favoritos';
  @override
  String get nightClock => 'Reloj nocturno';
  @override
  String get customTimer => 'Personalizado';
  @override
  String get noFavorites =>
      'Mantén pulsado un sonido para añadirlo a Favoritos.';
  @override
  String get noFavoritesTitle => 'Aún no hay sonidos favoritos';
  @override
  String get noSearchResults => 'Ningún sonido coincide con tu búsqueda';
  @override
  String get soundLoadError =>
      'No se pudo preparar este sonido. Inténtalo de nuevo.';
  @override
  String get tapToExit => 'Toca para salir';
  @override
  String get nowPlaying => 'Reproduciendo';
  @override
  String get mixer => 'Mezclador';
  @override
  String get pause => 'Pausa';
  @override
  String get play => 'Reproducir';
  @override
  String get stopAll => 'Detener todo';
  @override
  String get saveMix => 'Guardar mezcla';
  @override
  String get mixSaved => 'Mezcla guardada';
  @override
  String get nameYourMix => 'Ponle nombre a tu mezcla';
  @override
  String get save => 'Guardar';
  @override
  String get cancel => 'Cancelar';
  @override
  String get sleepTimer => 'Temporizador de sueño';
  @override
  String get timerOff => 'Desactivado';
  @override
  String timerMinutes(int m) => '$m min';
  @override
  String timerHours(int h) => '$h h';
  @override
  String get fadeOutNote => 'El sonido se desvanece suavemente al final';
  @override
  String timerEndsAt(String time) => 'Se desvanece a las $time';
  @override
  String get mixesTitle => 'Mezclas';
  @override
  String get yourMixes => 'Tus mezclas';
  @override
  String get curatedMixes => 'Mezclas seleccionadas';
  @override
  String get noMixesYet => 'Aún no tienes mezclas guardadas';
  @override
  String get noMixesHint =>
      'Reproduce varios sonidos a la vez y toca "Guardar mezcla" en el reproductor.';
  @override
  String get deleteMix => 'Eliminar mezcla';
  @override
  String get rewardedTitle => 'Abre todos los sonidos esta noche';
  @override
  String get rewardedBody =>
      'Mira un video corto. Los 102 sonidos y la mezcla se abren por 8 horas. Sin tarjeta.';
  @override
  String get rewardedButton => 'Ver video';
  @override
  String get rewardedDone => 'Listo. Todos los sonidos están abiertos por 8 horas.';
  @override
  String get rewardedFailed =>
      'El video aún no está listo. Inténtalo en un momento.';
  @override
  String get rewardedActive => 'Todos los sonidos están abiertos. Buenas noches.';
  @override
  String get editLabel => 'Editar';
  @override
  String get removeLabel => 'Quitar';
  @override
  String deleteMixConfirm(String name) =>
      '¿Eliminar "$name"? Tus otras mezclas quedan igual.';
  @override
  String mixSoundsCount(int n) => '$n sonidos';
  @override
  String get settingsTitle => 'Ajustes';
  @override
  String get generalSection => 'General';
  @override
  String get languageLabel => 'Idioma';
  @override
  String get themeLabel => 'Tema';
  @override
  String get themeSystem => 'Auto';
  @override
  String get themeLight => 'Claro';
  @override
  String get themeDark => 'Oscuro';
  @override
  String get timerSection => 'Temporizador de sueño';
  @override
  String get fadeDuration => 'Duración del desvanecimiento';
  @override
  String get fadeShort => '30 s';
  @override
  String get fadeMedium => '2 min';
  @override
  String get fadeLong => '5 min';
  @override
  String get keepPlayingNote =>
      'La reproducción continúa con la pantalla apagada. Usa el temporizador de sueño para detenerla automáticamente.';
  @override
  String get aboutSection => 'Acerca de';
  @override
  String get shareApp => 'Compartir app';
  @override
  String get shareText =>
      'Yo me duermo con esto: lluvia, olas del mar, ruido blanco y más, todo sin conexión.\n';
  @override
  String get shareSubject => 'Sonidos para Dormir';
  @override
  String get rateApp => 'Valorar la app';
  @override
  String get feedback => 'Enviar comentarios';
  @override
  String get feedbackSubject => 'Comentarios de Sonidos para Dormir';
  @override
  String get privacyPolicy => 'Política de privacidad';
  @override
  String get adPrivacyOptions => 'Opciones de privacidad de anuncios';
  @override
  String get termsOfUse => 'Términos de uso';
  @override
  String get ourApps => 'Más apps';
  @override
  String get aboutApp => 'Acerca de esta app';
  @override
  String get version => 'Versión';
  @override
  String get aboutBody =>
      'Mezcla sonidos ambientales: los colores de ruido se generan en tu dispositivo en tiempo real y las escenas ambientales son grabaciones reales incluidas. Sin streaming, totalmente sin conexión. Tus mezclas y ajustes permanecen en tu dispositivo. Los anuncios mostrados los sirve Google AdMob.';
  @override
  String get soundCredits => 'Créditos de sonido';
  @override
  String get resetApp => 'Borrar datos de la app';
  @override
  String get resetConfirm =>
      'Se borrarán tus mezclas guardadas y tus ajustes. Los sonidos siguen disponibles.';
  @override
  String get reset => 'Restablecer';
  @override
  String get pressBackAgainToExit => 'Pulsa atrás otra vez para salir';
  @override
  String get goalTitle => '¿Qué quieres de tus noches?';
  @override
  String get goalBody =>
      'Elige una. Te sugeriremos sonidos y mezclas que encajen.';
  @override
  String get goalFallAsleep => 'Dormirme más rápido';
  @override
  String get goalStayAsleep => 'Dormir más tiempo seguido';
  @override
  String get goalBlockNoise => 'Bloquear el ruido';
  @override
  String get goalBaby => 'Calmar a mi bebé';
  @override
  String get goalFocus => 'Concentrarme y relajarme';
  @override
  String get pickedForYou => 'Elegido para tu objetivo';
  @override
  String get proName => 'Sonidos para Dormir Pro';
  @override
  String get proTagline =>
      'Todos los sonidos y herramientas listos para tu noche';
  @override
  String get proBenefitSounds =>
      'Los 102 sonidos, incluidos lluvia, tormenta y tren';
  @override
  String get proBenefitMixer => 'Combina sonidos y guarda tus propias mezclas';
  @override
  String get notifChannelBedtime => 'Recordatorio de hora de dormir';
  @override
  String get notifChannelBedtimeDesc => 'Recordatorio diario para relajarte con sonidos de sueño';
  @override
  String get notifChannelTrial => 'Recordatorio de prueba';
  @override
  String get notifChannelTrialDesc => 'Aviso antes de que termine la prueba gratis';
  @override
  String get notifChannelWake => 'Alarma de despertar';
  @override
  String get notifChannelWakeDesc => 'Sonidos suaves de despertar que suben poco a poco';
  @override
  String get proBenefitTimer =>
      'Temporizador de sueño con desvanecimiento suave';
  @override
  String get proBenefitAds => 'Quitar todos los anuncios';
  @override
  String get planWeekly => 'Semanal';
  @override
  String get planMonthly => 'Mensual';
  @override
  String get planYearly => 'Anual';
  @override
  String get planLifetime => 'De por vida';
  @override
  String get bestValue => 'Mejor valor';
  @override
  String get oneTimePayment => 'Un solo pago, tuyo para siempre';
  @override
  String perWeekLabel(String p) => '$p / semana';
  @override
  String perMonthLabel(String p) => '$p / mes';
  @override
  String perYearLabel(String p) => '$p / año';
  @override
  String equivWeek(String p) => 'Solo $p por semana';
  @override
  String saveBadge(int n) => 'Ahorra un $n%';
  @override
  String trialLine(int n, String p) =>
      '$n días de prueba gratis, luego $p al año';
  @override
  String get trialReminder =>
      'Te avisaremos el día antes de que termine la prueba. Cancela cuando quieras en los ajustes de la tienda.';
  @override
  String ctaTrial(int n) => 'Empezar prueba gratis de $n días';
  @override
  String get ctaContinue => 'Continuar';
  @override
  String get ctaUnlock => 'Desbloquear Pro';
  @override
  String get restorePurchases => 'Restaurar compras';
  @override
  String get restoredOk => 'Pro restaurado. Qué bueno verte de nuevo.';
  @override
  String get restoreNone => 'No encontramos compras anteriores en esta cuenta.';
  @override
  String get purchaseFailed => 'La compra no se completó. Inténtalo de nuevo.';
  @override
  String get offersUnavailable =>
      'Los planes no se pueden cargar ahora. Revisa tu conexión e inténtalo de nuevo.';
  @override
  String get tryAgain => 'Reintentar';
  @override
  String get closeLabel => 'Cerrar';
  @override
  String welcomeRenewLine(String price) =>
      'El primer año tiene descuento. Después se renueva a $price al año hasta que lo canceles.';

  @override
  String get alarmLabel => 'Alarma para despertar';

  @override
  String get alarmSub =>
      'A tu hora suenan sonidos suaves que suben poco a poco';

  @override
  String get alarmTitle => 'Buenos días';

  @override
  String get alarmBody => 'Empiezan tus sonidos para despertar';

  @override
  String get routinesHeader => 'Rutinas para dormir';

  @override
  String routineName(String id) => switch (id) {
    'wind_down' => 'Relajación',
    'nap' => 'Siesta rápida',
    'deep' => 'Noche de sueño profundo',
    _ => 'Calmar al bebé',
  };

  @override
  String routineSub(int m) => 'Sonidos + temporizador de $m min';

  @override
  String get routineReminderTip => 'Activar recordatorio para dormir';

  @override
  String get statsTitle => 'Estadísticas de sueño';

  @override
  String get statsWeek => 'Esta semana';

  @override
  String get statsNights => 'Noches con sonidos';

  @override
  String get statsAvg => 'Promedio por noche';

  @override
  String get statsEmpty =>
      'Aún no hay escucha. Tu semana se llena cuando duermes con sonidos.';

  @override
  String get statsLocal => 'Se guarda solo en este dispositivo.';

  @override
  String statsDuration(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return "${h > 0 ? '$h h ' : ''}$m min";
  }

  @override
  String get soundTinRoofRain => 'Lluvia en techo de chapa';

  @override
  String get soundWindowRain => 'Lluvia en la ventana';

  @override
  String get soundSoftSurf => 'Oleaje suave';

  @override
  String get soundMountainRiver => 'Río de montaña';

  @override
  String get soundSnowWind => 'Viento de nieve';

  @override
  String get soundCampfire => 'Fogata';

  @override
  String get soundSpaceHum => 'Zumbido espacial';

  @override
  String get soundShower => 'Ducha';

  @override
  String get soundUnderwater => 'Bajo el agua';

  @override
  String get soundCaveDrips => 'Goteo en la cueva';

  @override
  String get autoRenewNote =>
      'Las suscripciones se renuevan automáticamente hasta que las canceles en los ajustes de tu cuenta de la tienda. El pago se carga a tu cuenta de la tienda al confirmar.';
  @override
  String get reasonSound => 'Este sonido forma parte de Pro.';
  @override
  String get reasonMixer => 'Combinar sonidos forma parte de Pro.';
  @override
  String get reasonTimer => 'El temporizador de sueño forma parte de Pro.';
  @override
  String get reasonSession =>
      'Esa fue tu primera noche. Desbloquea los 102 sonidos, las mezclas y el temporizador de sueño.';
  @override
  String get offerTitle => 'Una oferta de bienvenida, solo una vez';
  @override
  String offerBody(int n) =>
      '$n% de descuento en tu primer año de Pro. Esta oferta se muestra una sola vez.';
  @override
  String get offerCta => 'Aprovechar la oferta';
  @override
  String get offerDismiss => 'No, gracias';
  @override
  String get proActiveTitle => 'Ya tienes Pro';
  @override
  String get proActiveBody =>
      'Todos los sonidos y herramientas están desbloqueados.';
  @override
  String get manageSubscription => 'Gestionar suscripción';
  @override
  String get trialReminderTitle => 'Tu prueba termina mañana';
  @override
  String get trialReminderBody =>
      'Si Pro no es para ti, cancela cuando quieras en los ajustes de la tienda.';
  @override
  String get layerSounds => 'Añadir más sonidos';
  @override
  String get proBadge => 'PRO';
  @override
  String get goPro => 'Obtener Pro';
  @override
  String curatedMixName(String id) => switch (id) {
    'curated_rainy_night' => 'Noche de lluvia',
    'curated_deep_sleep' => 'Sueño profundo',
    'curated_cozy_cabin' => 'Cabaña acogedora',
    'curated_focus' => 'Concentración',
    'curated_baby_calm' => 'Calma para bebés',
    'curated_night_train' => 'Tren nocturno',
    'curated_forest_rain' => 'Lluvia en el bosque',
    'curated_distant_storm' => 'Tormenta lejana',
    _ => id,
  };
  @override
  String get soundDrizzle => 'Llovizna';
  @override
  String get soundMonsoonRain => 'Lluvia monzónica';
  @override
  String get soundPorchRain => 'Lluvia en el porche';
  @override
  String get soundRainGutter => 'Lluvia en el canalón';
  @override
  String get soundRollingThunder => 'Trueno rodante';
  @override
  String get soundApproachingStorm => 'Tormenta cercana';
  @override
  String get soundHeavyStorm => 'Tormenta fuerte';
  @override
  String get soundGentleSurf => 'Oleaje suave';
  @override
  String get soundDeepSwell => 'Marejada profunda';
  @override
  String get soundStormySea => 'Mar tormentoso';
  @override
  String get soundBabblingCreek => 'Arroyo murmurante';
  @override
  String get soundSlowRiver => 'Río lento';
  @override
  String get soundFountain => 'Fuente';
  @override
  String get soundBreeze => 'Brisa';
  @override
  String get soundStormWind => 'Viento de tormenta';
  @override
  String get soundCanyonWind => 'Viento del cañón';
  @override
  String get soundWinterWind => 'Viento invernal';
  @override
  String get soundCracklingFire => 'Fuego crepitante';
  @override
  String get soundEmbers => 'Brasas';
  @override
  String get soundDeskFan => 'Ventilador de mesa';
  @override
  String get soundCeilingFan => 'Ventilador de techo';
  @override
  String get soundExhaustFan => 'Extractor';
  @override
  String get soundRainAndThunder => 'Lluvia y truenos';
  @override
  String get soundWindAndRain => 'Viento y lluvia';
  @override
  String get soundOceanWind => 'Viento del océano';
  @override
  String get soundFireCrickets => 'Fuego y grillos';
  @override
  String get soundRainCrickets => 'Lluvia y grillos';
  @override
  String get soundStreamWind => 'Arroyo y viento';
  @override
  String get soundThunderOcean => 'Truenos sobre el mar';
  @override
  String get soundChimesBreeze => 'Campanas en la brisa';
  @override
  String get soundWaterfallRain => 'Cascada y lluvia';
  @override
  String get soundNightForest => 'Bosque nocturno';
  @override
  String get soundRainFan => 'Lluvia con ventilador';
  @override
  String get soundTrainRain => 'Tren bajo la lluvia';
  @override
  String get soundShushRain => 'Shhh y lluvia';
  @override
  String get soundHeartbeatShush => 'Latido y shhh';
  @override
  String get soundBrownRain => 'Ruido marrón y lluvia';
  @override
  String get soundPinkOcean => 'Ruido rosa y mar';
  @override
  String get soundAirplaneRain => 'Avión bajo la lluvia';
  @override
  String get soundCarRain => 'Coche bajo la lluvia';
  @override
  String get soundWhiteFan => 'Ruido blanco y ventilador';
  @override
  String get soundBrownWind => 'Ruido marrón y viento';
  @override
  String get soundPinkRain => 'Ruido rosa y lluvia';
  @override
  String get soundFireWind => 'Fuego y viento';
  @override
  String get soundStreamCrickets => 'Arroyo y grillos';
  @override
  String get soundChimesRain => 'Campanas bajo la lluvia';
  @override
  String get soundCaveWind => 'Gotas de cueva y viento';
}
