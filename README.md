# Lang Learn

A small, offline-first Flutter app for learning German vocabulary and phrases.
It uses bundled JSON for content, the device's system voice for pronunciation,
and on-device spaced-repetition progress for flashcard reviews.

## Run locally

Install the Flutter SDK and the toolchain for your target platform, then run:

```sh
flutter pub get
flutter run -d chrome
flutter build apk --release
```

The source is arranged by responsibility:

- `lib/models/` parses language content and defines flashcards and review intervals.
- `lib/data/` loads bundled language assets.
- `lib/services/` contains speech integration and local flashcard progress storage.
- `lib/ui/` contains the language picker, learning lists, and review flow.
- `assets/languages/` contains the language index and German content.
- `assets/icon/app-icon.png` is the source launcher icon. Regenerate platform icons
  with `dart run flutter_launcher_icons` after changing it.

Flashcard progress is saved locally for each language. New words are introduced
in sessions of up to 20 cards, and Again/Hard/Good/Easy ratings schedule the next
review interval.

The initial vocabulary and phrases are starter content and still require the
native-speaker review described in `plan.md` before release. Platform TTS voice
availability and audio behavior also need checks on real devices.
