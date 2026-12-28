# FinLearn swipeable reels feature

This is the video lessons feature module for integration into a Flutter app. It contains the vertical video feed, quiz slides, local progress storage, lesson manifest, and the nine MP4s referenced by the manifest.

## Integrate into an existing Flutter app

1. Copy `lib/video_lessons/` into the app's `lib/video_lessons/` folder.
2. Copy `assets/video_lessons/` into the app's `assets/video_lessons/` folder.
3. Add the packages from the main app root:

   ```powershell
   flutter pub add video_player shared_preferences
   ```

4. Make sure the main app's `pubspec.yaml` contains these assets under `flutter:`:

   ```yaml
   assets:
     - assets/video_lessons/lessons.json
     - assets/video_lessons/videos/
   ```

5. Open the feed from the app's Reels tab or a button:

   ```dart
   import 'video_lessons/feed_page.dart';

   Navigator.of(context).push(
     MaterialPageRoute(builder: (_) => const LessonFeedPage()),
   );
   ```

6. Run `flutter pub get`, then run the main app on a phone.

Do not replace the main app's `lib/main.dart`; connect `LessonFeedPage` to its existing navigation. Video files are bundled in the app, and quiz scores/watch progress use local `shared_preferences` storage.