# 🐍 Snake — Lazarus Games

A faithful recreation of the classic Nokia Snake game for iOS, built with Swift + SpriteKit.

## Features

- Classic 20×20 grid gameplay
- Swipe gesture controls
- Increasing speed as score grows
- 8-bit synthesized sound effects (no audio files needed)
- Haptic feedback on eat and die events
- Countdown before game starts
- Pause / resume with overlay menu
- High score persistence (UserDefaults)
- Animated menu with decorative snake
- Game Over screen with staggered animations and new-record detection
- Full Nokia dark green aesthetic

## Project Structure

```
Snake/
├── App/
│   ├── SnakeApp.swift          # @main entry point
│   └── ContentView.swift       # SwiftUI root wrapping SpriteKit
├── Scenes/
│   ├── MenuScene.swift         # Title screen
│   ├── GameScene.swift         # Main gameplay
│   └── GameOverScene.swift     # End screen
├── Models/
│   ├── Snake.swift             # Snake model (segments, movement, collision)
│   └── Direction.swift         # Direction enum
├── Managers/
│   ├── SoundManager.swift      # 8-bit sound synthesis via AVAudioEngine
│   └── HapticManager.swift     # Haptic feedback wrapper
└── Assets.xcassets/
    └── AppIcon.appiconset/     # 1024×1024 pixel-art icon
```

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Language | Swift 5.9+ |
| Game Engine | SpriteKit |
| UI | SwiftUI (host) + SpriteKit (game) |
| Audio | AVAudioEngine (synthesized) |
| Haptics | UIImpactFeedbackGenerator |
| Persistence | UserDefaults |
| Min iOS | 18.0 |

## Build Requirements

- macOS with Xcode 16+
- iOS 18.0+ Simulator or device
- No third-party dependencies

## Generate Xcode Project

This project uses [XcodeGen](https://github.com/yonaskolb/XcodeGen) to generate the `.xcodeproj`:

```bash
brew install xcodegen
xcodegen generate
open Snake.xcodeproj
```

## Controls

| Gesture | Action |
|---------|--------|
| Swipe Up | Move up |
| Swipe Down | Move down |
| Swipe Left | Move left |
| Swipe Right | Move right |
| Tap ⏸ | Pause / Resume |

## Scoring

- **+10 points** per food eaten
- Speed increases every time food is eaten
- High score saved locally and shown on menu

## Company

**Lazarus** — Building simple, fun iOS games.
