# Arcus iOS App - Claude Code Guide

## Project Overview

Arcus is a Swift/Objective-C iOS smart home management app that connects to the Arcus Platform via WebSocket. It uses a reactive architecture (RxSwift) and a local CocoaPods framework (Cornea) for platform communication.

- **Bundle ID:** `com.arcussmarthome.arcus`
- **Min iOS:** 8.0
- **Xcode:** 10.1
- **Language:** Swift 3.0/3.2 + Objective-C (migration to Swift 4.2 in progress)

## Repository Structure

```
arcusios/
├── i2app/                    # Main Xcode project
│   ├── i2app/                # App source (~481 Swift files)
│   ├── i2appTests/           # Unit tests (minimal, 4 files)
│   ├── CorneaPod/Cornea/     # Local pod: platform communication framework
│   ├── i2app.xcworkspace/    # Always open this (not .xcodeproj)
│   ├── Podfile               # CocoaPods dependencies
│   └── .swiftlint.yml        # Lint rules
├── docs/                     # Documentation
└── SWIFT4_MIGRATION_PLAN.md  # Active migration guide
```

## Build & Run

Always open `i2app/i2app.xcworkspace` (not `.xcodeproj`).

```bash
cd i2app
pod install
# Then open i2app.xcworkspace in Xcode 10.1
# Select "i2app-CI" scheme, iOS 10.0+ simulator
```

To build from the command line:
```bash
cd i2app
xcodebuild clean build \
  -workspace i2app.xcworkspace \
  -scheme i2app-CI \
  -destination 'generic/platform=iOS'
```

## Key Dependencies

- **RxSwift / RxCocoa** - Reactive programming (using older Variable<T> style)
- **SocketRocket / Starscream** - WebSocket clients
- **CocoaLumberjack** - Logging
- **PureLayout** - Auto layout
- **SDWebImage** - Image caching
- **PromiseKit** - Promises
- **CryptoSwift / Locksmith** - Keychain and crypto

## Architecture

- **Pattern:** MVP with some MVVM — Presenter classes paired with ViewControllers
- **Reactive:** RxSwift observables and `Variable<T>` for state (older RxSwift 3 style)
- **Cornea Pod:** Local framework wrapping all Arcus platform API communication
- **Generated code:** Iris capabilities/services/models are auto-generated via `build.gradle`; do not edit files in `CorneaPod/Cornea/Classes/Capabilities`, `Services`, or `Models`
- **UI:** Storyboard-based navigation

## Code Style

- Apache 2.0 license header on all Swift files
- SwiftLint enforced (max line length: 110)
- MARK pragmas to section code within files
- Extensions per protocol/responsibility
- `fileprivate`/`private` preferred over `internal` where appropriate
- `force_cast` and `force_try` produce warnings, not errors — avoid adding new ones

## Git Remotes

- **origin:** `git@github.com:wl-net/arcusios.git` (fork)
- **upstream:** `https://github.com/arcus-smart-home/arcusios.git` (original)

## Notes

- Do not edit generated files under `CorneaPod/Cornea/Classes/{Capabilities,Services,Models}/`
- The app is on Swift 3.0; follow existing patterns unless actively migrating (see `SWIFT4_MIGRATION_PLAN.md`)
- Tests are minimal — adding tests where feasible is welcome but not required for all changes
