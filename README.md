# StudySnap

My individual Flutter project for CROSS. I can take a photo of a page, pick one from the gallery or type a topic. OpenAI turns it into 5–10 flashcards. Once a deck is saved, I can study it offline.

## Run on Android

Open the project in Android Studio and start an emulator or connect a phone. You need Flutter and Android SDK Platform 37. Create `.env.studysnap.json` next to `pubspec.yaml` and put your own key in it:

```json
{"OPENAI_API_KEY": "your-key"}
```

```sh
flutter pub get
flutter run --dart-define-from-file=.env.studysnap.json
```

In Android Studio, the same `--dart-define-from-file=.env.studysnap.json` goes under **Additional run args**. The file is ignored by Git. A build made with your key includes it in the app, so leave out that flag when building an APK to share.

## How it works

- **Home** loads the decks from Hive. Each deck shows its date, card count and last score. I can open a deck or delete it here.
- **Generator** sends the text or photo to OpenAI. `AiService` reads the question/answer pairs. `DeckProvider` saves the deck and updates Home.
- **Study** shows one question at a time. Tap to see the answer, then choose **Known** or **Repeat**. At the end it saves the percentage marked Known.

[Study screen in airplane mode](study.png)

## Where to find each story

| Story | Code |
| --- | --- |
| US1 · List saved decks | [Home](lib/screens/home_screen.dart), [deck card](lib/widgets/deck_card.dart) |
| US2 · Take or pick a photo and preview it | [Camera service](lib/services/camera_service.dart), [Generator](lib/screens/generator_screen.dart) |
| US3 · Generate 5–10 cards from a photo | [OpenAI request and parser](lib/services/ai_service.dart), [loading and preview](lib/screens/generator_screen.dart) |
| US4 · Generate cards from text | [Generator](lib/screens/generator_screen.dart), [same API call](lib/services/ai_service.dart) |
| US5 · Show new decks on Home | [Deck provider](lib/providers/deck_provider.dart), [Home](lib/screens/home_screen.dart) |
| US6 · Keep cards and scores offline | [Hive storage](lib/services/storage_service.dart), [deck model](lib/models/card_deck.dart) |
| US7 · Tap a card to reveal its answer | [Study](lib/screens/study_screen.dart), [flashcard view](lib/widgets/flashcard_view.dart) |
| US8 · Count Known and Repeat and show the result | [Study](lib/screens/study_screen.dart), [round summary](lib/widgets/study_summary.dart) |
| US9 · Delete a deck from Home and storage | [Home](lib/screens/home_screen.dart), [deck provider](lib/providers/deck_provider.dart), [Hive storage](lib/services/storage_service.dart) |

I switched from Gemini to OpenAI Chat Completions during development. Both were options in the spec. The round summary is part of Study, so the app has three screens.

Run `flutter analyze` and `flutter test` to check the project.

## AI Usage

I wrote the Flashcard model with ChatGPT’s help. I used Codex for the screens, deck model, shared state, OpenAI requests, camera/gallery, local storage, tests and README.

Based on the [FHTW Flutter starter](https://github.com/FHTW-CPD/starter-flutter).
