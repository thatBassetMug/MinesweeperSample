# Minesweeper

A SwiftUI implementation of Minesweeper part of a puzzle practice series. 

## Gameplay

- Tap a cell to reveal it; cells with zero adjacent mines flood-fill their neighbors
- Long-press to flag a suspected mine
- Win by revealing every non-mine cell; lose by tapping a mine

Note: gameplay might not be totally true to the original, wrote it based off memory.

## Project Structure

```
Minesweeper/
├── App/       # App entry point and assets
├── Model/     # Game state, grid, cells, difficulty
└── View/      # SwiftUI views
```

- `Model/GameModel.swift` — grid generation, mine placement, reveal/flag logic, win/lose detection
- `Model/Cell.swift`, `CellContent.swift`, `Coord.swift` — grid primitives
- `Model/GameState.swift`, `GameDifficulty.swift` — game lifecycle
- `View/ContentView.swift` — board rendering and input handling

## Requirements

- Xcode 15+
- iOS 17+

## Running

Open `Minesweeper.xcodeproj` in Xcode and run the `Minesweeper` scheme on a simulator or device.

## Tests

- `MinesweeperTests/` — unit tests
- `MinesweeperUITests/` — UI tests

Run with `Cmd+U` in Xcode.
