# iOS App Template (Basic)

A small SwiftUI app template: MVVM-C, a service locator (`InjectableContainer`), Combine and Swift concurrency. It has one screen (Home) and no third-party packages. Start a new app from it and add only what the app needs.

## Read first

- `BasicTemplate/Doc/AI_INTEGRATION_GUIDE.md`: how to add screens and services, and which doc to read for what.
- `BasicTemplate/Doc/AI_ARCHITECTURE_AND_STANDARDS.md`: architecture, conventions, logging, build configuration.

`README.md` is the overview for people. To use this template as a reference from another project (copy only what it needs and rename), see `sample_project_playbook.md`.

## Where things go

- Screens: one folder per screen in `BasicTemplate/ViewsAndViewModels/`, registered in `Coordinator/AppCoordinator.swift` (ScreenId case, `buildView`, `createViewModel`, factory method). `Home/` is the worked example.
- Navigation: `Core/MVVM-C/` and `Coordinator/`. ViewModels send events; the coordinator navigates.
- Dependency injection: `Core/Injection/`. Register in `AppRoot/InjectableContainer+Ext.swift` (`registerAll`); previews and tests use `InjectableContainer.makePreview()` / `preparePreview()` from `AppRoot/InjectableContainer+Preview.swift`.
- Shared data: `Models/AppDataStore.swift` holds in-memory data several screens share. `Models/AppModel.swift` is only for app lifecycle (`isActive`, `lifecyclePublisher`).
- Saved settings: `Services/UserDefaultsService.swift` with typed keys in `Services/UserDefaultKeys.swift`.
- Errors and loading: convert errors with `AppError.map(_:)` (`Core/Errors/AppError.swift`); screens that load data hold a `LoadState` (`Core/State/LoadState.swift`) and fill it with `LoadState.capture`.
- Logging: `Utils/Logger.swift`.
- Build settings: `Config/Debug.xcconfig`, `Config/Release.xcconfig`, and `Config/Info.plist` to expose a value to the app.

## Rules

- Dependency injection is `InjectableContainer` and `@InjectableProperty`. Factory is forbidden; add no other DI library.
- Add no third-party packages unless asked.
- The app target defaults to main-actor isolation. Mark plain value types that cross actors `nonisolated`.
- Views never navigate and never call services directly; they call their ViewModel.
- Network calls, files and databases live in a service in `Services/` behind a protocol, never in a ViewModel.
- Log through `Logger` with a privacy level (private by default); never `print`.
- Keep `AppDataStore` small: data only one screen uses belongs in that screen's ViewModel.

## Naming

The project, app target, scheme and source folder are `BasicTemplate`; the test targets are `BasicTemplateTests` and `BasicTemplateUITests`. The bundle IDs are `com.example.basictemplate`, `com.example.basictemplate.tests` and `com.example.basictemplate.uitests`. `com.example` is a placeholder: change all three to your own reverse domain for each app (target > Signing & Capabilities, or `PRODUCT_BUNDLE_IDENTIFIER` in the project). `DEVELOPMENT_TEAM` is empty in the project, so pick your own team under Signing & Capabilities before running on a device. The name under the app icon is `INFOPLIST_KEY_CFBundleDisplayName` ("Basic Template").

## Growing the app

The full template has worked code for networking, caching, databases, sync, sign-in, deep links, tabs, onboarding, feature flags, analytics, a design system and test helpers, each written up as a pattern (`Patterns/<CODE>.md`, with the catalog in `Patterns/README.md`). When this app needs one, read that pattern in the full template and copy its files into the same folders here (`Core/<Area>/`, `Services/`, `Coordinator/`), keeping this template's names and rules.

## Build and test

```bash
xcodebuild -project BasicTemplate.xcodeproj -scheme BasicTemplate -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build
```

```bash
xcodebuild -project BasicTemplate.xcodeproj -scheme BasicTemplate -destination 'platform=iOS Simulator,name=iPhone 17 Pro' test -only-testing:BasicTemplateTests
```

UI tests: `-only-testing:BasicTemplateUITests -parallel-testing-enabled NO`.
