# Score Recorder

A SwiftUI app for tracking Pickleball and Badminton scores on Apple Watch and iPhone.

## Features

### Apple Watch
- Quick match setup (Badminton, Pickleball Singles/Doubles)
- Tap-to-score interface (top half = Player 1, bottom half = Player 2)
- Pickleball doubles server tracking (0-0-2 format)
- Undo last point
- Haptic feedback on score changes
- Game/match win alerts

### iPhone
- Full match setup with custom player names
- Scoring interface with visual score cards
- **Match History** with SwiftData persistence
- Statistics (total matches, wins, win rate)
- Sport type filtering

### Sync
- Real-time sync between Watch and iPhone via WatchConnectivity
- Watch works standalone without iPhone

## Supported Sports

| Sport | Points to Win | Win By | Games |
|-------|---------------|--------|-------|
| Badminton | 21 | 2 (max 30) | Best of 3 |
| Pickleball Singles | 11 | 2 (max 15) | 1 |
| Pickleball Doubles | 11 | 2 (max 15) | 1 + server tracking |

## Requirements

- iOS 26.0+ / watchOS 26.0+
- Xcode 16+
- Swift 6.0+

## Project Structure

```
scoreRecorder/
├── Shared/                      # Swift Package - shared models & logic
│   └── Sources/Shared/
│       ├── Models/              # Match, Game, Player, ScoringRules
│       └── Engine/              # ScoringEngine (all game logic)
├── scoreRecorder/               # iOS app
│   ├── Views/
│   │   ├── Setup/               # Match setup views
│   │   ├── Match/               # Active match scoring
│   │   └── History/             # Match history & stats
│   ├── ViewModels/              # MVVM view models
│   ├── Data/                    # SwiftData persistence
│   └── Connectivity/            # iPhone sync manager
└── scoreRecorder Watch App/     # watchOS app
    ├── Views/                   # Watch UI
    ├── ViewModels/              # Watch state management
    └── Connectivity/            # Watch sync manager
```

## Building

1. Open `scoreRecorder.xcodeproj` in Xcode
2. Select scheme:
   - `scoreRecorder` for iPhone
   - `scoreRecorder Watch App` for Apple Watch
3. Choose destination (simulator or device)
4. Build and run (Cmd+R)

**Note:** Requires iOS 26 / watchOS 26 simulator runtime. Install via:
Xcode → Settings → Platforms → + → iOS 26

## Architecture

- **MVVM** with `@Observable` and `@MainActor`
- **Shared Package** for cross-platform code reuse
- **ScoringEngine** handles all game logic centrally
- **WatchConnectivity** for device sync
- **SwiftData** for iPhone match persistence
