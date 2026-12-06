# Sleep Sounds: White Noise

Offline sleep sounds for Android and iOS: rain, ocean, white/pink/brown noise
and more, all synthesized on-device in real time. Mix sounds, set a sleep
timer with fade-out, save your mixes. No accounts, no streaming.

- Package: `com.roidnet.sleepsounds.whitenoise`
- CI: GitHub Actions (`.github/workflows/ci.yml`)
- Release: `.github/workflows/android_release.yml` (signing + Telegram via repo secrets)

## Baby mode
Baby category at the end of the sound catalog: shushing (synthesized on-device),
womb heartbeat, soft pink noise and gentle fan. Selecting the category shows a
hearing-safety note (keep volume low, phone away from the crib), citing the AAP
parenting site healthychildren.org, fetched Nov 30 2026. UI strings in all six
locales (EN, AR, DE, ES, FR, TR); fastlane store text is EN only.

## Sleep planner
Bedtime/wake calculator with approximate 90-minute cycles, editable sleep latency, CDC age ranges and EN+AR UI (Arabic not native-reviewed). CDC: https://cdc.gov/sleep/about/ and NSF: https://www.thensf.org/what-are-the-sleep-stages/ fetched Nov 30 2026. Cycles vary; this is a planning aid, not a medical prediction or alarm. No workflow was run, local gates only.

iOS metadata: `fastlane/metadata/ios/<locale>/` is the canonical iOS source; top-level `fastlane/metadata/<locale>/` dirs are synced copies of it.

Versioning: `pubspec.yaml` 1.0.0+1 is a placeholder; `android_release.yml` sets version name/code from its manual workflow inputs at build time (internal builds have used vc3-vc6).
