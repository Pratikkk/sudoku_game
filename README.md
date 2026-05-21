# Sudoku Game 🧩

A beautiful, modern Sudoku game built with Flutter featuring daily challenges, multiple difficulty levels, and a polished user experience.

## Features

- 🎮 **Three Difficulty Levels**: Easy, Medium, and Hard
- 📅 **Daily Challenge**: A new puzzle every day for all players
- 🌙 **Dark Mode**: Toggle between light and dark themes
- 💾 **Auto-Save**: Resume your game anytime
- ⏱️ **Timer & High Scores**: Track your best times
- ✏️ **Note Mode**: Add pencil marks to cells
- 🔍 **Smart Highlights**: See related cells and matching numbers
- ↩️ **Undo**: Take back moves
- 💡 **Hints**: Get help when stuck (limited uses)
- ❌ **Mistake Tracking**: 3 strikes and you're out
- 🎉 **Celebration**: Confetti animation when you win!

## Getting Started

### Prerequisites

- Flutter SDK (>=3.12.0)
- Dart SDK (>=3.12.0)

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd sudoku_game

# Install dependencies
flutter pub get

# Run the app
flutter run
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── sudoku_board.dart     # Game state and data models
├── providers/
│   └── sudoku_provider.dart  # Riverpod state management
├── screens/
│   ├── home_screen.dart      # Main menu
│   └── game_screen.dart      # Game play screen
├── services/
│   ├── puzzle_generator.dart # Sudoku puzzle generation
│   └── storage_service.dart  # Local persistence
├── theme/
│   └── app_theme.dart        # App theming and colors
└── widgets/
    ├── confetti_overlay.dart # Win celebration
    ├── game_controls.dart    # Undo, Erase, Notes, Hints
    ├── number_pad.dart       # Number input buttons
    ├── sudoku_cell.dart      # Individual cell widget
    └── sudoku_grid.dart      # 9x9 game board
```

## How to Play

1. **Select a cell** by tapping on it
2. **Enter a number** using the number pad at the bottom
3. **Use note mode** to add pencil marks for possibilities
4. **Complete the grid** so each row, column, and 3x3 box contains 1-9

### Controls

- **Undo**: Revert your last move
- **Erase**: Clear the selected cell
- **Notes**: Toggle note mode for pencil marks
- **Hint**: Reveal the correct number for a cell (costs 1 hint)

## Technologies Used

- [Flutter](https://flutter.dev) - UI framework
- [Riverpod](https://riverpod.dev) - State management
- [SharedPreferences](https://pub.dev/packages/shared_preferences) - Local storage
- [Google Fonts](https://pub.dev/packages/google_fonts) - Typography

## License

MIT License - feel free to use this project for learning or personal use!
