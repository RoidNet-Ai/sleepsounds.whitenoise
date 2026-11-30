/// CDC About Sleep and NSF What Are the Sleep Stages, read Nov 30 2026.
/// https://cdc.gov/sleep/about/
/// https://www.thensf.org/what-are-the-sleep-stages/
/// Approximate cycles, not a prediction of sleep stages or alertness.
int shiftClock(int clockMinutes, int delta) => (clockMinutes + delta) % 1440;
int bedtime(int wakeMinutes, int cycles, int latencyMinutes) =>
    shiftClock(wakeMinutes, -cycles * 90 - latencyMinutes);
int wakeTime(int bedMinutes, int cycles, int latencyMinutes) =>
    shiftClock(bedMinutes, cycles * 90 + latencyMinutes);
String clockText(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

/// Minimum daily sleep in hours, from CDC. Max null means 7+.
(int, int?) sleepHours(int ageYears) {
  if (ageYears < 1) throw ArgumentError('Use the infant reference table');
  if (ageYears < 3) return (11, 14);
  if (ageYears < 6) return (10, 13);
  if (ageYears < 13) return (9, 12);
  if (ageYears < 18) return (8, 10);
  if (ageYears < 61) return (7, null);
  if (ageYears < 65) return (7, 9);
  return (7, 8);
}
