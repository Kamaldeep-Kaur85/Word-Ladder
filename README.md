# 🪜 Word Ladder – Word Puzzle Game

<p align="center">

  **Think Smart. Change One Letter. Reach the Target!**

  A fun and interactive word puzzle game built using Flutter and Dart.

</p>

---

## 🎮 About The Game

**Word Ladder** is an interactive English word puzzle game where players transform a starting word into a target word by changing exactly one letter at a time.

Every intermediate word must be a valid English word. Challenge your vocabulary, improve your spelling skills and solve increasingly difficult word puzzles!

### ✨ Example Gameplay

```text
     CAT
      ↓
     COT
      ↓
     DOT
      ↓
     DOG
```

Change one letter at each step to reach the target word!

---

## 🚀 Key Features

- 🏠 **Interactive Home Screen** – View your current level and game progress.
- 🎯 **Multiple Levels** – Play dynamically generated word challenges.
- 🔓 **Level Unlocking** – Unlock new levels by completing previous ones.
- 🔄 **Replay Levels** – Play previously completed levels again.
- 📖 **Online Dictionary** – Validate English words using an online dictionary API.
- 💡 **Smart Hints** – Get a suggested next word when you need help.
- 🏆 **Scoring System** – Earn scores based on your performance.
- ❤️ **Mistake Tracking** – Track mistakes and remaining chances.
- 🎉 **Completion Popup** – Celebrate successful level completion.
- 🎨 **Colorful UI** – Enjoy an attractive and interactive interface.

---

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | User interface development |
| Dart | Application logic |
| HTTP Package | API integration |
| Free Dictionary API | English word validation |
| Material Design | UI components |
| Breadth-First Search (BFS) | Finding word transformation paths |
| DartPad | Online development and preview |

---

## 📂 Project Structure

```text
word_ladder/
│
├── android/
│   └── Android configuration
│
├── web/
│   └── Web configuration
│
├── lib/
│   └── main.dart
│       ├── WordLadderApp
│       ├── GameScreen
│       ├── Home Screen
│       ├── Level Selection
│       ├── Gameplay Screen
│       ├── Word Validation
│       ├── Dictionary API
│       ├── Level Generation
│       ├── Hint System
│       ├── Score Calculation
│       └── Completion Dialog
│
└── pubspec.yaml
```

*The current DartPad implementation contains the game logic in a single main.dart file.*

---

## 🎲 How To Play

1. Open the game and select **Play**.
2. Choose an available level.
3. Observe the starting word and target word.
4. Enter a new English word by changing exactly one letter.
5. Press **Submit Word** to validate your answer.
6. Use hints if you need help.
7. Reach the target word to complete the level.
8. Unlock the next level and continue playing!

---

## 💡 Game Rules

- Change exactly ONE letter at a time.
- Every entered word must be a valid English word.
- All words must have the same length as the starting word.
- Reach the target word to complete the challenge.
- Use hints to discover a possible next word.

---

## 🔌 API Integration

The game uses the **Free Dictionary API** to validate submitted English words.

API Endpoint:

```text
https://api.dictionaryapi.dev/api/v2/entries/en/{word}
```

The application sends an HTTP GET request and checks the API response to determine whether the entered word exists.

---

## 🧠 Game Logic

The game uses **Breadth-First Search (BFS)** to find a valid transformation path between two words.

The algorithm explores words that differ by exactly one letter and reconstructs a possible path from the starting word to the target word.

This logic is also used by the hint system to suggest the next word.

---

## 📈 Future Improvements

- 📚 Expand the English word database.
- ♾️ Generate more unique and challenging levels.
- 💾 Save game progress permanently.
- 🌟 Add daily word challenges.
- ⏱️ Introduce a timer-based game mode.
- 🥇 Add leaderboards and achievements.
- 🔊 Add sound effects and animations.

---

## ▶️ Run The Project
Run code in Android Studio

---

