# CLAUDE.md

This file provides guidance for Claude Code when working on this project.

## Project Overview

Score Recorder is a SwiftUI app for tracking Pickleball and Badminton match scores on Apple Watch and iPhone. It uses a shared Swift Package for cross-platform code reuse.

## Tech Stack

- **Language:** Swift 6.0
- **UI Framework:** SwiftUI
- **Platforms:** iOS 26.0+, watchOS 26.0+
- **Architecture:** MVVM with @Observable
- **Persistence:** SwiftData (iOS only)
- **Sync:** WatchConnectivity framework

## Key Files

### Shared Package (Business Logic)
- `Shared/Sources/Shared/Engine/ScoringEngine.swift` - Core scoring logic, win detection, undo
- `Shared/Sources/Shared/Models/Match.swift` - Match state container
- `Shared/Sources/Shared/Models/Game.swift` - Individual game with server tracking
- `Shared/Sources/Shared/Models/ScoringRules.swift` - Sport-specific rules

### Watch App
- `scoreRecorder Watch App/Views/WatchScoreView.swift` - Main scoring UI
- `scoreRecorder Watch App/Views/WatchSetupView.swift` - Match setup
- `scoreRecorder Watch App/ViewModels/WatchMatchViewModel.swift` - Watch state

### iOS App
- `scoreRecorder/Views/Match/ActiveMatchView.swift` - iPhone scoring UI
- `scoreRecorder/Views/History/MatchHistoryView.swift` - Match history list
- `scoreRecorder/Data/PersistedMatch.swift` - SwiftData model

## Architecture Notes

1. **ScoringEngine** is the single source of truth for game logic
2. **ViewModels** use `@MainActor @Observable` pattern
3. **Watch app runs standalone** (`WKRunsIndependentlyOfCompanionApp = YES`)
4. **Connectivity is optional** - apps work without sync

## Common Tasks

### Adding a New Sport
1. Add case to `SportType` enum in `Shared/Sources/Shared/Models/SportType.swift`
2. Add default rules in `ScoringRules.swift`
3. Update setup views for both platforms

### Modifying Scoring Logic
All scoring logic is in `ScoringEngine.swift`. Key methods:
- `scorePoint()` - Handle point scoring
- `undoLastPoint()` - Rollback last action
- `checkGameWin()` / `checkMatchWin()` - Win conditions

### Building
- Requires iOS 26 / watchOS 26 simulator runtime
- Install via: Xcode → Settings → Platforms → + → iOS 26

## Testing

Run tests from Xcode or command line:
```bash
xcodebuild test -scheme scoreRecorder -destination 'platform=iOS Simulator,name=iPhone 16'
```

## File Naming Conventions

- Views: `*View.swift`
- ViewModels: `*ViewModel.swift`
- Models: Named after entity (e.g., `Match.swift`, `Game.swift`)
- Watch-specific: Prefixed with `Watch*`
