# Language Basics

A small, offline-first Flutter reference app for German basics. It uses bundled
JSON for content and the device's system voice for pronunciation.

## Run locally

Install the Flutter SDK and an Android, iOS, desktop, or Chrome toolchain. This
checkout contains the app source; generate the platform wrapper files, then run:

```sh
flutter create --platforms=web,android,ios,windows,macos .
flutter pub get
flutter run -d chrome
```

The source is arranged by responsibility:

- `lib/models/` parses and validates the language-neutral content schema.
- `lib/data/` loads bundled language assets.
- `lib/services/` contains platform speech integration.
- `lib/ui/` contains the language picker and reference tabs.
- `assets/languages/` contains the language index and German content.

The initial vocabulary and phrases are starter content and still require the
native-speaker review described in `plan.md` before release. Platform TTS voice
availability and audio behavior also need checks on real devices.
