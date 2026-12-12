# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

ScreenNote is a menu-bar macOS utility for drawing annotations (pen, shapes, arrows, text) on a
full-screen transparent overlay, toggled by a global keyboard shortcut. Target: macOS 15.0+,
Swift 6.2 (with `ExistentialAny` upcoming feature enabled).

## Build & Test

The app shell lives in `ScreenNote.xcodeproj` (source under `ScreenNote/`) and embeds the local Swift
Package `LocalPackage/`, which contains essentially all source code.

The `xcode` MCP tools (`mcp__xcode__BuildProject`, `mcp__xcode__RunAllTests`, etc.) are the
preferred way to build and run tests — fall back to `xcodebuild` only when MCP is unavailable.
Do not use `swift build` / `swift test`: String Catalog and Asset Catalog resources in
`UserInterface` are only handled correctly by Xcode's build system, and code that reads
`Bundle.main` (e.g. `LogService`) expects the app or xctest bundle.

On the `xcodebuild` fallback, run tests from `LocalPackage/` with the `LocalPackage-Package` scheme.
SwiftPM generates that scheme for the package, so it is not listed at the repository root — from
there the equivalent is the `ScreenNote` scheme and its `UnitTest.xctestplan`.

```
xcodebuild build -project ScreenNote.xcodeproj -scheme ScreenNote -destination 'platform=macOS,arch=arm64'
cd LocalPackage && xcodebuild test -scheme LocalPackage-Package -destination 'platform=macOS,arch=arm64'
```

Tests live only in the SPM package (`DataSourceTests`, `ModelTests`) and use Swift Testing
(`@Test`, `#expect`). There are no UI tests and no linter configured.

## Architecture (LUCA)

The codebase follows the [LUCA architecture](https://github.com/Kyome22/LUCA) — three SPM library
targets with strict layering:

- **`DataSource`** — leaf layer. Holds `Entities` (plain values: `AppState`, `AsyncStreamBundle`,
  `Object`, `CanvasState`, etc.), `Dependencies` (thin `Sendable` wrappers around system APIs),
  and `Repositories` (composed of dependencies). Every dependency conforms to `DependencyClient`
  and exposes `liveValue` + `testValue` so tests can inject overrides via
  `testDependency(of:injection:)`.
- **`Model`** — depends on `DataSource`. Holds `Services` (stateless workers wired in
  `AppDelegate`, e.g. canvas object editing and shortcut registration) and `Stores`
  (`@MainActor @Observable` view-models conforming to `Composable`). Also exposes
  `AppDependencies`, the bag of all dependency clients passed everywhere, plus the `AppDelegate`.
- **`UserInterface`** — depends on `DataSource` + `Model`. Holds SwiftUI `Scenes` and `Views`. The overlay
  NSPanels are presented by `WindowScene` from [SceneMessenger](https://github.com/Kyome22/SceneMessenger),
  and `PanelService` opens and closes them through `SceneMessengerClient`. Localized strings
  and assets live in `UserInterface/Resources`.

Never invert these dependencies (UI must not be imported by Model; Model must not be imported by DataSource).

### Stores and the Composable pattern

Stores implement `Composable`: they expose an `Action` enum and a `reduce(_ action:)` async
function, with `send(_:)` calling `reduce` then forwarding to a parent-provided `action` closure.
This is the only way views mutate state. When adding a new screen, create a `Store` in
`Model/Stores/`, define its `Action`, and pair it with a SwiftUI `View` that calls `store.send(...)`.

Actions are named after the event, not the SwiftUI modifier that fires them: `.viewAppeared(String)` /
`.viewDisappeared` for the view lifecycle, `.xxxButtonTapped`, `.xxxToggleSwitched(Bool)`,
`.xxxPickerSelected(T)`, `.xxxChanged(T)`, and `.xxxResponse(...)` for async results.

### Cross-cutting state

Global app state flows through `AppStateClient` (an `AllocatedUnfairLock<AppState>`). Async
streams in `AppState` are produced by services and consumed by stores via `for await` loops
launched inside `reduce(.viewAppeared)` and cancelled in `reduce(.viewDisappeared)`. Canvas state, canvas visibility, and shortcut settings/commands
all flow through these streams.

`AppDependencies.shared` is the live singleton injected through the `\.appDependencies` SwiftUI
environment value; tests construct one via `AppDependencies.testDependencies(...)`, overriding
only the clients they care about.

### Debug flags

In Debug builds, the `RESET_USER_DEFAULTS` and `SHOW_ALL_DATA` environment variables (value `YES`)
reset or dump UserDefaults on launch. Both are in the `ScreenNote` scheme, disabled by default.

## Code Conventions

`CODING_STYLE.md` defines the authoritative style rules (language, naming, comments, formatting) —
read and follow it when editing code.
