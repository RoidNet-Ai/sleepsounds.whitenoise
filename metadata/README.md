# Store metadata (Sleep Sounds)
Layout follows fastlane supply (android/) and deliver (ios/). Languages with a store listing (all six UI languages): English (en-US), Arabic (Play ar, App Store ar-SA), Turkish (Play tr-TR, App Store tr), German (de-DE), Spanish (es-ES), French (fr-FR).
- android/<locale>/title.txt (30), short_description.txt (80), full_description.txt (4000), changelogs/<versionCode>.txt (500, 3 = next release), images/phoneScreenshots/1-8.png, images/featureGraphic.png
- ios/<locale>/name.txt (30), subtitle.txt (30), keywords.txt (100), promotional_text.txt (170), description.txt (4000), release_notes.txt, urls, header.png and search.png (creative assets are uploaded in App Store Connect, not by deliver)
- ios/screenshots/<locale>/01-10 (1320x2868, iPhone 6.9")
Keyword volumes for TR/DE/ES/FR came from keywords.roidnet.com (analyze, Nov 27 2026).
Upload later: `fastlane supply --metadata_path metadata/android --skip_upload_apk --skip_upload_aab` and `fastlane deliver --metadata_path metadata/ios --screenshots_path metadata/ios/screenshots --skip_binary_upload`.
