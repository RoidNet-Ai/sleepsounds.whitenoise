import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import 'dsp.dart';

enum SoundCategory { noise, water, nature, home, travel, baby }

class SoundDef {
  const SoundDef({
    required this.id,
    required this.category,
    required this.icon,
    required this.make,
    required this.nameOf,
    required this.color,
  });

  final String id;
  final SoundCategory category;
  final IconData icon;
  final SoundGenerator Function() make;
  final String Function(Strings s) nameOf;

  /// Accent color used on the tile when active.
  final Color color;
}

/// The full catalog. Order within a category is the display order.
final List<SoundDef> kSoundCatalog = [
  // Noise colors
  SoundDef(
    id: 'white_noise',
    category: SoundCategory.noise,
    icon: Icons.grain,
    make: WhiteNoiseGenerator.new,
    nameOf: (s) => s.soundWhiteNoise,
    color: const Color(0xFFB0BEC5),
  ),
  SoundDef(
    id: 'pink_noise',
    category: SoundCategory.noise,
    icon: Icons.graphic_eq,
    make: PinkNoiseGenerator.new,
    nameOf: (s) => s.soundPinkNoise,
    color: const Color(0xFFF48FB1),
  ),
  SoundDef(
    id: 'brown_noise',
    category: SoundCategory.noise,
    icon: Icons.waves,
    make: BrownNoiseGenerator.new,
    nameOf: (s) => s.soundBrownNoise,
    color: const Color(0xFFA1887F),
  ),
  // Water
  SoundDef(
    id: 'rain',
    category: SoundCategory.water,
    icon: Icons.water_drop_outlined,
    make: RainGenerator.new,
    nameOf: (s) => s.soundRain,
    color: const Color(0xFF64B5F6),
  ),
  SoundDef(
    id: 'heavy_rain',
    category: SoundCategory.water,
    icon: Icons.thunderstorm_outlined,
    make: () => RainGenerator(heavy: true),
    nameOf: (s) => s.soundHeavyRain,
    color: const Color(0xFF42A5F5),
  ),
  SoundDef(
    id: 'thunderstorm',
    category: SoundCategory.water,
    icon: Icons.bolt_outlined,
    make: ThunderstormGenerator.new,
    nameOf: (s) => s.soundThunderstorm,
    color: const Color(0xFF7986CB),
  ),
  SoundDef(
    id: 'ocean',
    category: SoundCategory.water,
    icon: Icons.sailing_outlined,
    make: OceanGenerator.new,
    nameOf: (s) => s.soundOcean,
    color: const Color(0xFF4DD0E1),
  ),
  SoundDef(
    id: 'stream',
    category: SoundCategory.water,
    icon: Icons.stream_outlined,
    make: StreamGenerator.new,
    nameOf: (s) => s.soundStream,
    color: const Color(0xFF4DB6AC),
  ),
  SoundDef(
    id: 'waterfall',
    category: SoundCategory.water,
    icon: Icons.waterfall_chart,
    make: WaterfallGenerator.new,
    nameOf: (s) => s.soundWaterfall,
    color: const Color(0xFF81D4FA),
  ),
  // Nature
  SoundDef(
    id: 'wind',
    category: SoundCategory.nature,
    icon: Icons.air,
    make: WindGenerator.new,
    nameOf: (s) => s.soundWind,
    color: const Color(0xFF90A4AE),
  ),
  SoundDef(
    id: 'crickets',
    category: SoundCategory.nature,
    icon: Icons.nights_stay_outlined,
    make: CricketsGenerator.new,
    nameOf: (s) => s.soundCrickets,
    color: const Color(0xFF9CCC65),
  ),
  SoundDef(
    id: 'fireplace',
    category: SoundCategory.nature,
    icon: Icons.local_fire_department_outlined,
    make: FireplaceGenerator.new,
    nameOf: (s) => s.soundFireplace,
    color: const Color(0xFFFF8A65),
  ),
  // Home
  SoundDef(
    id: 'fan',
    category: SoundCategory.home,
    icon: Icons.toys_outlined,
    make: FanGenerator.new,
    nameOf: (s) => s.soundFan,
    color: const Color(0xFFA5D6A7),
  ),
  SoundDef(
    id: 'air_conditioner',
    category: SoundCategory.home,
    icon: Icons.ac_unit_outlined,
    make: AirConditionerGenerator.new,
    nameOf: (s) => s.soundAirConditioner,
    color: const Color(0xFF80DEEA),
  ),
  SoundDef(
    id: 'hair_dryer',
    category: SoundCategory.home,
    icon: Icons.dry_outlined,
    make: () => FanGenerator(toneHz: 900, wobbleHz: 2.4),
    nameOf: (s) => s.soundHairDryer,
    color: const Color(0xFFCE93D8),
  ),
  // Travel
  SoundDef(
    id: 'airplane',
    category: SoundCategory.travel,
    icon: Icons.flight_outlined,
    make: AirplaneGenerator.new,
    nameOf: (s) => s.soundAirplane,
    color: const Color(0xFF90CAF9),
  ),
  SoundDef(
    id: 'car_ride',
    category: SoundCategory.travel,
    icon: Icons.directions_car_outlined,
    make: CarRideGenerator.new,
    nameOf: (s) => s.soundCarRide,
    color: const Color(0xFFFFCC80),
  ),
  SoundDef(
    id: 'green_noise',
    category: SoundCategory.noise,
    icon: Icons.blur_on,
    make: GreenNoiseGenerator.new,
    nameOf: (s) => s.soundGreenNoise,
    color: const Color(0xFF81C784),
  ),
  SoundDef(
    id: 'rain_leaves',
    category: SoundCategory.water,
    icon: Icons.eco_outlined,
    make: RainLeavesGenerator.new,
    nameOf: (s) => s.soundRainLeaves,
    color: const Color(0xFFAED581),
  ),
  SoundDef(
    id: 'distant_thunder',
    category: SoundCategory.water,
    icon: Icons.cloud_outlined,
    make: () => ThunderstormGenerator(rainMix: 0.12, rumble: 3.2),
    nameOf: (s) => s.soundDistantThunder,
    color: const Color(0xFF9FA8DA),
  ),
  SoundDef(
    id: 'brook',
    category: SoundCategory.water,
    icon: Icons.opacity_outlined,
    make: () => StreamGenerator(lowHz: 1700, highHz: 380, rateHz: 4),
    nameOf: (s) => s.soundBrook,
    color: const Color(0xFF80CBC4),
  ),
  SoundDef(
    id: 'wind_chimes',
    category: SoundCategory.nature,
    icon: Icons.notifications_none_outlined,
    make: WindChimesGenerator.new,
    nameOf: (s) => s.soundWindChimes,
    color: const Color(0xFFFFE082),
  ),
  SoundDef(
    id: 'washing_machine',
    category: SoundCategory.home,
    icon: Icons.local_laundry_service_outlined,
    make: WashingMachineGenerator.new,
    nameOf: (s) => s.soundWashingMachine,
    color: const Color(0xFFB39DDB),
  ),
  SoundDef(
    id: 'heartbeat',
    category: SoundCategory.home,
    icon: Icons.favorite_border,
    make: HeartbeatGenerator.new,
    nameOf: (s) => s.soundHeartbeat,
    color: const Color(0xFFEF9A9A),
  ),
  SoundDef(
    id: 'train',
    category: SoundCategory.travel,
    icon: Icons.train_outlined,
    make: TrainGenerator.new,
    nameOf: (s) => s.soundTrain,
    color: const Color(0xFFBCAAA4),
  ),
  SoundDef(
    id: 'tin_roof_rain',
    category: SoundCategory.water,
    icon: Icons.roofing_outlined,
    make: () => RainGenerator(
      lpHz: 5200,
      hpHz: 700,
      dropChance: 0.007,
      dropDecay: 0.994,
      dropHpHz: 4200,
      bodyGain: 0.55,
      dropGain: 0.9,
    ),
    nameOf: (s) => s.soundTinRoofRain,
    color: const Color(0xFF90CAF9),
  ),
  SoundDef(
    id: 'window_rain',
    category: SoundCategory.water,
    icon: Icons.window_outlined,
    make: () => RainGenerator(
      lpHz: 2000,
      hpHz: 220,
      dropChance: 0.0024,
      dropDecay: 0.9985,
      dropHpHz: 1800,
      bodyGain: 0.55,
      dropGain: 1.0,
    ),
    nameOf: (s) => s.soundWindowRain,
    color: const Color(0xFF81D4FA),
  ),
  SoundDef(
    id: 'soft_surf',
    category: SoundCategory.water,
    icon: Icons.waves,
    make: () => OceanGenerator(loopSeconds: 30, swellCycles: 7),
    nameOf: (s) => s.soundSoftSurf,
    color: const Color(0xFF4DD0E1),
  ),
  SoundDef(
    id: 'mountain_river',
    category: SoundCategory.water,
    icon: Icons.landscape_outlined,
    make: () => StreamGenerator(lowHz: 3300, highHz: 950, rateHz: 10),
    nameOf: (s) => s.soundMountainRiver,
    color: const Color(0xFFA5D6A7),
  ),
  SoundDef(
    id: 'snow_wind',
    category: SoundCategory.nature,
    icon: Icons.ac_unit,
    make: () =>
        WindGenerator(baseHz: 120, rangeHz: 380, gustHz: 0.045, level: 1.7),
    nameOf: (s) => s.soundSnowWind,
    color: const Color(0xFFB3E5FC),
  ),
  SoundDef(
    id: 'campfire',
    category: SoundCategory.nature,
    icon: Icons.local_fire_department_outlined,
    make: () => FireplaceGenerator(
      lowHz: 380,
      crackleChance: 0.0019,
      crackleGain: 1.0,
      bodyGain: 2.2,
    ),
    nameOf: (s) => s.soundCampfire,
    color: const Color(0xFFFFAB91),
  ),
  SoundDef(
    id: 'space_hum',
    category: SoundCategory.noise,
    icon: Icons.auto_awesome,
    make: SpaceHumGenerator.new,
    nameOf: (s) => s.soundSpaceHum,
    color: const Color(0xFFB39DDB),
  ),
  SoundDef(
    id: 'shower',
    category: SoundCategory.home,
    icon: Icons.shower_outlined,
    make: () => FanGenerator(toneHz: 2200, wobbleHz: 0.35),
    nameOf: (s) => s.soundShower,
    color: const Color(0xFF80DEEA),
  ),
  SoundDef(
    id: 'underwater',
    category: SoundCategory.water,
    icon: Icons.scuba_diving_outlined,
    make: UnderwaterGenerator.new,
    nameOf: (s) => s.soundUnderwater,
    color: const Color(0xFF4FC3F7),
  ),
  SoundDef(
    id: 'cave_drips',
    category: SoundCategory.nature,
    icon: Icons.water_drop_outlined,
    make: CaveDripsGenerator.new,
    nameOf: (s) => s.soundCaveDrips,
    color: const Color(0xFF9FA8DA),
  ),
  // Baby: soft, steady sounds parents use for infant sleep. The baby
  // category shows a safe-volume note (see strings: babyVolumeNote).
  SoundDef(
    id: 'baby_shush',
    category: SoundCategory.baby,
    icon: Icons.child_care,
    make: ShushGenerator.new,
    nameOf: (s) => s.soundBabyShush,
    color: const Color(0xFFCE93D8),
  ),
  SoundDef(
    id: 'baby_womb',
    category: SoundCategory.baby,
    icon: Icons.favorite_outline,
    make: HeartbeatGenerator.new,
    nameOf: (s) => s.soundBabyWomb,
    color: const Color(0xFFF48FB1),
  ),
  SoundDef(
    id: 'baby_pink',
    category: SoundCategory.baby,
    icon: Icons.cloud_outlined,
    make: PinkNoiseGenerator.new,
    nameOf: (s) => s.soundBabyPink,
    color: const Color(0xFFB39DDB),
  ),
  SoundDef(
    id: 'baby_fan',
    category: SoundCategory.baby,
    icon: Icons.air,
    make: FanGenerator.new,
    nameOf: (s) => s.soundBabyFan,
    color: const Color(0xFF90CAF9),
  ),
];

SoundDef soundById(String id) => kSoundCatalog.firstWhere(
  (d) => d.id == id,
  orElse: () => kSoundCatalog.first,
);

String categoryName(Strings s, SoundCategory c) => switch (c) {
  SoundCategory.baby => s.catBaby,
  SoundCategory.noise => s.catNoise,
  SoundCategory.water => s.catWater,
  SoundCategory.nature => s.catNature,
  SoundCategory.home => s.catHome,
  SoundCategory.travel => s.catTravel,
};
