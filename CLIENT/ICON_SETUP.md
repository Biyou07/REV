ICON SETUP — Light / Dark icons for iOS & Android

This guide walks through using your four provided images to set up light/dark app icons for iOS and Android.

Images you must provide (place them in the workspace root `app icons` folder):

1. iOS light (1024x1024) -> copy to `CLIENT/ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png`
2. iOS dark (1024x1024) -> copy to `CLIENT/ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024-dark.png`
3. Android light (512x512) -> copy to `CLIENT/android/app/src/main/res/mipmap-anydpi-v26/ic_foreground_light.png`
4. Android dark (512x512) -> copy to `CLIENT/android/app/src/main/res/mipmap-anydpi-v26/ic_foreground_dark.png`

High-level steps

1. Generate default icons with `flutter_launcher_icons` (this seeds all required sizes).
2. Replace / add the iOS dark images and expanded AppIcon entries (Contents.json updated already).
3. Copy the Android 512 images into the `mipmap-anydpi-v26` folder and replace the adaptive icon xmls (templates created).
4. Rebuild.

Detailed steps

A) Add flutter_launcher_icons to the CLIENT `pubspec.yaml` temporarily.

Add this configuration under the `dev_dependencies` section and at top-level (example):

flutter_icons:
android: true
ios: true
image_path: "app icons/android-light-512.png" # change to your light Android image for initial generation
adaptive_icon_background: "#FFFFFF"
adaptive_icon_foreground: "app icons/android-light-512.png"

Add to `dev_dependencies`:

dev_dependencies:
flutter_launcher_icons: ^0.10.0

Then run:

```bash
cd REV/CLIENT
flutter pub get
flutter pub run flutter_launcher_icons:main
```

This generates icon sizes in `android/app/src/main/res/` and `ios/Runner/Assets.xcassets/AppIcon.appiconset/` using the single image you pointed to.

B) Replace iOS assets with your 2 iOS images and the filenames used in `Contents.json`.

- Copy your iOS light 1024x1024 as:
  `CLIENT/ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png`
- Copy your iOS dark 1024x1024 as:
  `CLIENT/ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024-dark.png`

IMPORTANT: After copying the 1024 images, you still need the smaller sizes. Use `sips` (macOS) or ImageMagick to generate smaller sizes from the 1024 files. Example using `sips` (bash):

```bash
# from iOS light source
sips -z 40 40     "Icon-App-1024x1024@1x.png" --out "Icon-App-20x20@2x.png"
sips -z 60 60     "Icon-App-1024x1024@1x.png" --out "Icon-App-20x20@3x.png"
# repeat for all sizes required by Contents.json. Example list below.
```

Required example sizes (generate from 1024):

- Icon-App-20x20@2x.png (40x40)
- Icon-App-20x20@3x.png (60x60)
- Icon-App-29x29@1x.png (29x29)
- Icon-App-29x29@2x.png (58x58)
- Icon-App-29x29@3x.png (87x87)
- Icon-App-40x40@2x.png (80x80)
- Icon-App-40x40@3x.png (120x120)
- Icon-App-60x60@2x.png (120x120)
- Icon-App-60x60@3x.png (180x180)
- Icon-App-76x76@1x.png (76x76)
- Icon-App-76x76@2x.png (152x152)
- Icon-App-83.5x83.5@2x.png (167x167)

And the corresponding dark filenames use the `-dark` suffix. For each generated light asset also generate the dark variant from your dark 1024 image with the same target sizes.

C) Android: copy your two 512 images and plug them into adaptive icon template.

- Copy Android light 512 to:
  `CLIENT/android/app/src/main/res/mipmap-anydpi-v26/ic_foreground_light.png`
- Copy Android dark 512 to:
  `CLIENT/android/app/src/main/res/mipmap-anydpi-v26/ic_foreground_dark.png`

We added these adaptive icon XML templates:

- `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml` (light) — uses `@mipmap/ic_foreground_light` and `@color/ic_launcher_background`.
- `android/app/src/main/res/mipmap-anydpi-v26-night/ic_launcher.xml` (dark) — uses `@mipmap/ic_foreground_dark` and `@color/ic_launcher_background_night`.

If `flutter_launcher_icons` already created `ic_launcher.xml`, replace its content with these templates. Make sure the foreground PNGs are in `mipmap-anydpi-v26` (or `drawable-anydpi-v24`) with the names above.

D) Colors and backgrounds

A small `colors.xml` was added at `android/app/src/main/res/values/colors.xml`. Adjust the hex colors to match background style. You can instead create `ic_background_light.png` and `ic_background_dark.png` and reference them from the XMLs.

E) Rebuild

After copying images and generating the smaller iOS sizes, run the builds/tests:

```bash
# from REV/CLIENT
flutter clean
flutter pub get
# Android
flutter build apk --release
# iOS (macOS):
flutter build ios --no-codesign
```

Notes & tips

- The `Contents.json` used by Xcode requires the `appearances` array for light/dark per image — the AppIcon `Contents.json` in `CLIENT/ios/Runner/Assets.xcassets/AppIcon.appiconset/` was updated for this.
- You must generate all icon sizes (both light and dark) from the 1024 sources; iOS will not scale from a 512 Android icon.
- `flutter_launcher_icons` simplifies initial generation, but final light/dark switching requires the manual steps above.

If you want, I can:

- Generate the smaller iOS icon PNGs here if you upload the two 1024 images.
- Copy your Android 512 images into the repo and finish wiring the XML references.

XML and Contents.json templates used are already placed in the repo; just drop your images into the paths specified.
