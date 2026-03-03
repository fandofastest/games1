# GridMind – Logic Puzzle Game

## App Icon Suggestion
A minimalist 4x4 grid with 3 colorful squares (Blue, Orange, Green) and one empty space with a glowing white subtle aura. The background is a soft dark gray with rounded corners.

## Feature Graphic Concept (1024x500)
A dynamic 3D angled shot of a multi-colored solved puzzle grid floating above a dark gradient background. The text "GridMind: Challenge Your Logic" in clean, sans-serif typography on the left.

## Play Store Short Description
Challenge your brain with GridMind! The ultimate colored-grid logic puzzle game.

## Play Store Full Description
Welcome to GridMind – the ultimate logic puzzle game that will test your brain power!

Your goal is simple but challenging: complete the grid by tapping cells to change their colors. However, you must follow the logic rules to win:
1. No identical colors can be adjacent horizontally or vertically.
2. Each row and column must contain an equal number of each color.

Features:
- **3 Difficulty Levels**: Start Easy with 4x4 grids, progress to Medium 6x6, and master the Hard 8x8 levels.
- **300 Brain-Teasing Puzzles**: Hundreds of unique levels to keep you entertained for hours.
- **Daily Challenge**: Come back every day for a brand new logic puzzle.
- **Hint System & Undo**: Stuck? Use a hint to reveal a cell, or undo your last move.
- **Clean, Minimalist Design**: Enjoy the smooth animations, Light & Dark mode support, and visually pleasing colors.
- **Offline Play**: Play anytime, anywhere without an internet connection!

Can you solve them all? Download GridMind now and challenge your logic!

## Privacy Policy Template
**Effective Date:** [Date]

This privacy policy applies to the GridMind app (hereby referred to as "Application") for mobile devices that was created by [Your Company/Name] as a Free/Freemium service. This service is intended for use "AS IS".

**Information Collection and Use**
The Application does not require you to provide any personally identifiable information. The Application does use third-party services that may collect information used to identify you.

Link to the privacy policy of third-party service providers used by the Application:
*   [Google Play Services](https://policies.google.com/privacy)
*   [AdMob](https://support.google.com/admob/answer/6128543?hl=en)

**Log Data**
In the case of an error in the Application, data and information (through third-party products) may be collected on your phone called Log Data.

**Changes to This Privacy Policy**
We may update our Privacy Policy from time to time. Thus, you are advised to review this page periodically for any changes.

**Contact Us**
If you have any questions or suggestions about our Privacy Policy, do not hesitate to contact us at [Your Email].

## Step-by-Step Run Instructions
1. Ensure Flutter (version 3.6.0 or higher) and Dart are installed.
2. Run `flutter clean` to ensure a fresh state.
3. Run `flutter pub get` to download dependencies.
4. If testing AdMob on Android, open `android/app/src/main/AndroidManifest.xml` and ensure `<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="ca-app-pub-3940256099942544~3347511713"/>` is present inside `<application>`.
5. Run `dart generate_puzzles.dart` to make sure the puzzle templates are generated.
6. Run `flutter run` on an emulator or physical device.

## AdMob Setup Instructions
In `android/app/src/main/AndroidManifest.xml`, add the following inside `<application>`:
```xml
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="ca-app-pub-xxxxxxxxxxxxxxxx~yyyyyyyyyy"/> <!-- Replace with real App ID -->
```
For iOS, update `ios/Runner/Info.plist`:
```xml
<key>GADApplicationIdentifier</key>
<string>ca-app-pub-xxxxxxxxxxxxxxxx~yyyyyyyyyy</string> <!-- Replace with real App ID -->
```
