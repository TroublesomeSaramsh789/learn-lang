Language Basics App — Full Project Plan

A pocket reference app for language basics: pick a language → see its alphabet, core vocabulary, and survival phrases. Teen-level tone. English as the base language, German as the first target. Not a course, not step-by-step, no grammar lectures.
1. Product definition

What it is: A fast, offline-friendly reference. Tap a letter, word, or phrase, hear it spoken by the device's own voice.

What it is not: A lesson app, a spaced-repetition system, a grammar tutor, an account-based product.

Target user: A teenager curious about German who wants to know how to say "what's up", how to pronounce ß, and whether "Digga" is safe to say to a teacher.

Platforms: iOS, Android, Windows, macOS — one identical UI everywhere. Linux is out of scope for TTS reasons (see §6).

MVP scope, frozen:

    One target language (German), English base.

    Three tabs: Alphabet, Words, Phrases.

    Static bundled content, no backend, no accounts, no sync.

    System TTS for all audio.

2. Content plan (the real work — ~80% of the effort)
2.1 Alphabet — 30 entries

26 letters plus ä ö ü ß. Each entry: character, letter name, plain-English pronunciation hint, one example word.

Must explicitly cover the traps a teen will hit: w = "v", v = "f", z = "ts", ei = "eye", ie = "ee", eu/äu = "oy", ch, sch, ß.
2.2 Words — target ~150–200
Category	~Count	Examples
Greetings & politeness	15	hallo, tschüss, danke, bitte, entschuldige
Numbers	25	eins…zwanzig, hundert, tausend
Colors	12	rot, blau, grün
Family & people	15	Mutter, Bruder, Freund, Leute
Food & drink	20	Wasser, Brot, Käse, Pommes
Time & days	20	heute, morgen, Montag
Question words	10	was, wer, wo, wann, warum, wie
Pronouns & basics	15	ich, du, er, wir, ja, nein, vielleicht
Common verbs	25	sein, haben, gehen, essen, machen
Adjectives	20	gut, schlecht, groß, klein, cool
School / teen life	20	Schule, Handy, Hausaufgaben, chillen
Slang (flagged)	10	Digga, Alter, krass, geil, läuft

Each word: German, English meaning, one example sentence, register flag where relevant.
2.3 Phrases — target ~40–60

Grouped by situation: greeting someone, introducing yourself, asking for help, ordering food, directions, "I don't understand / say it slower", emergencies, and a casual/slang group. The slang group is the teen hook — but every entry carries a clear register label ("casual — friends only", "don't say to a teacher").
2.4 Tone rules

    One line of "why" max per entry: "Wie geht's? — literally 'how goes it', used like 'what's up'."

    No conjugation tables, no case names, no declension talk.

    Short example sentences a 15-year-old would actually say.

2.5 Quality gate

Every German entry gets checked by a native speaker before it ships. This is non-negotiable — machine translation and TTS both produce confidently wrong output, especially on umlauts and idioms.
3. Data design
3.1 Format: bundled JSON (not SQLite)

For ~250 static, read-only entries, JSON is the right call: version-controllable, trivially diffable, no setup, loaded into memory at startup and filtered in Dart.

Switch to SQLite only if you later need full-text search over hundreds of entries, complex multi-filter queries, or user-generated data (favorites, notes, progress). At that point: sqflite on mobile + sqflite_common_ffi on desktop. Do not start there.
3.2 Schema (language-agnostic from day one)
json

{
  "id": "de",
  "name": "German",
  "nativeName": "Deutsch",
  "base": "en",
  "ttsLocale": "de-DE",
  "alphabet": [
    { "char": "W", "name": "weh", "hint": "sounds like English 'v'", "example": "Wasser" },
    { "char": "ß", "name": "eszett", "hint": "sharp 's', like 'ss'", "example": "Straße" }
  ],
  "categories": [
    {
      "id": "greetings",
      "title": "Greetings",
      "words": [
        { "de": "hallo", "en": "hello", "example": "Hallo, wie geht's?", "register": "neutral" },
        { "de": "Digga", "en": "dude / bro", "example": "Digga, was geht?", "register": "slang — friends only" }
      ]
    }
  ],
  "phrases": [
    {
      "situation": "introducing yourself",
      "de": "Ich heiße …",
      "en": "My name is …",
      "note": "literally 'I am called …'",
      "register": "neutral"
    }
  ]
}

Keep target-language keys generic so a future es.json or fr.json drops in with zero code changes. Do not attempt English-as-a-target in v1 — it needs its own base language and doubles schema complexity for no MVP value.
3.3 File layout
text

assets/
  languages/
    index.json          // list of available languages for the home screen
    de.json             // full German content

4. Technology stack
Concern	Decision	Why
Framework	Flutter	One Dart codebase → identical UI on iOS, Android, Windows, macOS
Data	Bundled JSON	Static, read-only, ~250 entries
Audio	flutter_tts (system voices)	No MP3s, no cloud, no licensing
Backend	None	Static assets only
State management	Minimal — setState / ValueNotifier	No app-wide state worth a library yet
Navigation	Simple BottomNavigationBar + Navigator	Three tabs

Avoid pulling in Riverpod/Bloc/GoRouter for an app this size. Add them only when a real need appears.

Implementation standards — efficient and maintainable

    Keep responsibilities clear: a small repository loads and validates bundled language data, presentation widgets render it, and a focused TTS service owns voice setup and speech. Keep these boundaries lightweight; do not build a generic framework for a single-language MVP.

    Prefer straightforward, idiomatic Dart and Flutter. Use descriptive names, small cohesive widgets and methods, immutable models where practical, and const constructors for static UI. Keep shared behavior in one place instead of duplicating it across tabs.

    Load and parse bundled data once, then reuse it. Avoid unnecessary rebuilds, repeated asset reads, and work in build methods. Use asynchronous APIs without blocking the UI, and handle loading, malformed data, missing voices, and speech errors with clear user-facing fallbacks.

    Keep dependencies and abstractions proportional to the product. Add a package or a layer only when it removes real complexity or supports a concrete requirement. Document non-obvious decisions and data conventions, not self-explanatory code.

    Review each change for correctness, readability, accessibility, and platform behavior. Add focused automated checks for data parsing and important behavior as the app grows; keep the normal development loop fast.

    Done means the feature works, its failure states are handled, and another developer can understand and change it without tracing duplicated or unnecessarily tangled logic.

5. UI plan
text

HomeScreen (language select)
  └─ LanguageScreen (German)
       ├─ Tab 1: Alphabet  → grid of letters → tap = speak + show hint/example
       ├─ Tab 2: Words     → category grid → word list → tap = speak
       └─ Tab 3: Phrases   → situation list → phrase cards → tap = speak

Design rules:

    Big tap targets (min 48dp), phone-first layout that also reads well in a desktop window.

    Every speakable item has a visible speaker icon and a pressed/playing state.

    Slang entries carry a colored register badge — visible, not hidden in a footnote.

    Empty/error state: if no German TTS voice exists, show the plain-English pronunciation hint instead of failing silently.

6. TTS plan

Use flutter_tts exclusively. Set setLanguage("de-DE") before every speak call; list voices once at startup with getVoices to confirm a German voice is installed.

Platform notes to test early:
Platform	Status	Caveat
Android	✅	Voice quality varies by OEM
iOS	✅	No sound in silent mode — show an in-app note
Windows	✅	UWP voices; check German is installed
macOS	✅	Built-in voices
Linux	❌	flutter_tts doesn't support it — out of scope

The UI will be uniform everywhere; the voice won't be. That's acceptable and expected for system TTS.
7. Development environment (browser-first)

Primary loop: write code → flutter run -d chrome → hot reload.
Recommended: VS Code + Flutter extension

    Install Flutter SDK, VS Code, and the official Flutter + Dart extensions.

    Run flutter run -d chrome. Press r for hot reload — stable for web since Flutter 3.41.

    Best balance of editor comfort and speed for day-to-day work.

Zero-install alternative: GitHub Codespaces

    Configure a Codespace with Dart + Flutter pre-installed and port-forwarding for the web preview.

    Full terminal, so flutter run -d chrome works the same as locally.

    Good if you want to code from any machine or a Chromebook.

Quick experiments: DartPad

    For testing a widget or a JSON-shape idea before committing it to the project.

Note on final builds

Browser development covers 95% of the work, but shipping needs real toolchains:

    Android: flutter build apk / appbundle — needs Android SDK (works on any OS).

    iOS: flutter build ipa — requires macOS + Xcode.

    Windows/macOS: built on their own OS.

Plan for a CI service (Codemagic or GitHub Actions with Flutter) when you're ready to produce store builds — that way you never need a Mac in your daily loop.
8. Build order & milestones
Phase 0 — Content spec (the ground truth)

Draft de.json: full alphabet, starter vocabulary, and phrases. The JSON now has 30 alphabet entries, 192 words, and 54 phrases; structural validation passes. Native-speaker verification remains a release gate, so Phase 0 is not complete until that review happens.
Phase 1 — Project skeleton

flutter create, add flutter_tts, assets/languages/ wired in pubspec.yaml, index.json + de.json loading through a small LanguageRepository class.
App source, dependency declarations, bundled assets, typed parsing, and repository are implemented. Generate platform wrapper files with `flutter create` when the Flutter SDK is available.
Done when: platform files are generated and a debug build loads the language name; asset loading and parsing have clear error handling and remain isolated from presentation code.
Phase 2 — Static prototype (ugly is fine)

Home screen → language screen → three tabs rendering lists from JSON. No styling.
Implemented: home language picker and three tabs render bundled German JSON with shared models and reusable UI components. Build verification remains pending because the Flutter SDK is not installed in the current environment.
Phase 3 — Audio

Tap-to-speak on letters, words, phrases. Voice availability check at startup. Fallback to hint text when no de-DE voice exists. Test on Chrome, then on one real Android and one real iPhone (silent-mode check).
Implemented: tap-to-speak, voice/language availability probing, visible playback state, and error messaging behind a focused speech service. Platform audio checks and native-device fallback verification remain outstanding.
Phase 4 — Polish

Card design, letter grid, register badges, speaker icons and playing states, responsive layout for desktop windows, app icon and name.
Implemented: card layout, alphabet grid, register badges, speaker controls and width-constrained desktop-friendly layout. Visual review on phone and desktop sizes remains outstanding.
Phase 5 — Fill content

Expand to the full ~150–200 words and ~40–60 phrases. Native-speaker verification pass on the whole set.
Implemented: 192 words and 54 phrases across the planned starter categories. Native-speaker verification remains outstanding; content is not release-ready until verified.
Phase 6 — Ship

    Web: deploy the Flutter web build to Netlify/Vercel/Cloudflare Pages (free).

    Android: signed appbundle via CI → Play Store internal testing.

    iOS: ipa via CI (Codemagic) → TestFlight.

    Desktop: Windows/macOS bundles if you want them.

Phase 7 — Later (only after v1 is live)

Search across entries → favorites → a light "guess the meaning" quiz → a second target language (Spanish or French) to prove the schema generalizes.
9. Pitfalls to avoid

    No grammar lessons. The moment "Nominative vs. Accusative" appears, you've built the app you said you weren't building.

    Don't skip audio quality control. Pronunciation is the product. TTS voice availability must be handled, not assumed.

    Always flag slang register. It's the teen hook, but an unlabelled "Digga" gets someone in trouble.

    No CMS, no admin panel, no backend until there are 2+ languages and hand-editing JSON actually hurts.

    No state-management library until a real need shows up.

    Native-speaker check is a gate, not a nice-to-have.

    Don't add English-as-a-target in v1 — it breaks the base-language model.

    Watch the Linux TTS gap — if "PC" must include Linux, the audio plan needs rethinking before, not after, content is done.

10. Immediate next actions

    Arrange native-speaker review of the full German content before release.

    With the Flutter SDK installed, generate platform files, run flutter pub get, and launch the app in Chrome.

    Check pronunciation and layout on Chrome, Android, iPhone (including silent mode), Windows, and macOS as available.

If you want, I can draft that first de.json — full alphabet table plus the greetings and slang categories — in the exact format above, so Phase 0 is done before you write a line of Dart.
