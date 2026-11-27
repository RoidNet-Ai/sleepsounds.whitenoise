# Store metadata (Sleep Sounds)
Layout follows fastlane supply (android/) and deliver (ios/). Languages with a store listing: English (en-US) and Arabic (Play ar, App Store ar-SA), the two languages the app UI supports.
- android/<locale>/title.txt (30), short_description.txt (80), full_description.txt (4000), changelogs/<versionCode>.txt (500, 3 = next release), images/phoneScreenshots/1-8.png, images/featureGraphic.png
- ios/<locale>/name.txt (30), subtitle.txt (30), keywords.txt (100), promotional_text.txt (170), description.txt (4000), release_notes.txt, urls, header.png and search.png (creative assets are uploaded in App Store Connect, not by deliver)
- ios/screenshots/<locale>/01-10 (1320x2868, iPhone 6.9")
Not ready: TR, DE, ES, FR (UI is EN/AR only; add UI first).
Upload later: `fastlane supply --metadata_path metadata/android --skip_upload_apk --skip_upload_aab` and `fastlane deliver --metadata_path metadata/ios --screenshots_path metadata/ios/screenshots --skip_binary_upload`.
