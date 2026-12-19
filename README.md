# iOS App Template (Basic)

A minimal SwiftUI starter for iOS apps. It uses MVVM-C (Model, View, ViewModel, Coordinator), a coordinator for navigation and a small built-in dependency container. It has no third-party packages.

Use it to start a new app, or as a reference that an AI assistant copies from into an existing project (see [Using it from another project](#using-it-from-another-project)).

## What's included

- **One empty Home screen** (a View and a ViewModel) to replace with your first screen.
- **Navigation:** an `AppCoordinator` that owns the navigation stack, sheets and full-screen covers. ViewModels send events and the coordinator navigates. A flow such as onboarding can have its own child coordinator, shown as a sheet or full-screen cover.
- **Dependency injection:** `InjectableContainer` and `@InjectableProperty`. Everything is registered in one place (`registerAll()`), and previews and tests use their own container.
- **Shared data:** `AppDataStore`, in-memory data that several screens read and change while the app runs.
- **Saved settings:** `UserDefaultsService` with typed keys, plus in-memory debug flags in debug builds.
- **Errors and loading:** `AppError` (one error type for screens) and `LoadState` (idle, loading, loaded, failed).
- **Logging:** `Logger` on top of OSLog, private by default.
- **Tests:** Swift Testing unit tests and XCTest UI tests.
- **Guides for AI assistants:** architecture rules and step-by-step guides in `BasicTemplate/Doc/`, starting from [For AI assistants](#for-ai-assistants) below.

## For AI assistants

Read this section before changing code, then [`AI_INTEGRATION_GUIDE.md`](BasicTemplate/Doc/AI_INTEGRATION_GUIDE.md) (how to add screens and services, and which doc to read for what) and [`AI_ARCHITECTURE_AND_STANDARDS.md`](BasicTemplate/Doc/AI_ARCHITECTURE_AND_STANDARDS.md) (architecture, conventions, logging, build configuration). Start from this template and add only what the app needs. To copy from it into another project, follow [`sample_project_playbook.md`](sample_project_playbook.md) instead.

### Where things go

Paths are under `BasicTemplate/` unless they start with `Config/`.

- **Screens:** one folder per screen in `ViewsAndViewModels/`, registered in `Coordinator/AppCoordinator.swift` (see [Adding a screen](#adding-a-screen)). `Home/` is the smallest example of the View and ViewModel pair.
- **Navigation:** `Core/MVVM-C/` and `Coordinator/`. ViewModels send events; the coordinator navigates.
- **Dependency injection:** `Core/Injection/`. Register in `AppRoot/InjectableContainer+Ext.swift` (`registerAll`). Previews and tests use `InjectableContainer.makePreview()` or `preparePreview()` from `AppRoot/InjectableContainer+Preview.swift`.
- **Shared data:** `Models/AppDataStore.swift` holds in-memory data that several screens share. `Models/AppModel.swift` is only for app lifecycle (`isActive`, `lifecyclePublisher`).
- **Saved settings:** `Services/UserDefaultsService.swift`, with typed keys in `Services/UserDefaultKeys.swift`.
- **Errors and loading:** convert errors with `AppError.map(_:)` (`Core/Errors/AppError.swift`). Screens that load data hold a `LoadState` (`Core/State/LoadState.swift`) and fill it with `LoadState.capture`.
- **Logging:** `Utils/Logger.swift`.
- **Build settings:** `Config/Debug.xcconfig` and `Config/Release.xcconfig`; `Config/Info.plist` exposes a value to the app.

### Rules

- Dependency injection is `InjectableContainer` and `@InjectableProperty`. Factory is forbidden; add no other DI library.
- Add no third-party packages unless asked.
- The app target defaults to main-actor isolation. Mark plain value types that cross actors `nonisolated`.
- Views never navigate and never call services directly; they call their ViewModel.
- Network calls, files and databases live in a service in `Services/` behind a protocol, never in a ViewModel.
- Log through `Logger` with a privacy level (private by default); never `print`.
- Keep `AppDataStore` small: data only one screen uses belongs in that screen's ViewModel.
- Playbooks always use numbered sections and subsections (`## 1.`, `### 1.1`).

## Requirements

- Xcode 26 or later
- iOS 17.6 or later
- Swift 5 language mode, with the app target isolated to the main actor by default

## Getting started

1. Open `BasicTemplate.xcodeproj`.
2. Select the **BasicTemplate** target, then under **Signing & Capabilities**:
   - choose your own **Team** (it is empty in the template);
   - change the bundle ID prefix `com.example` to your own reverse domain. Do the same for the two test targets (`.tests` and `.uitests`).
3. Build and run the **BasicTemplate** scheme on an iPhone simulator.
4. Run the tests from Xcode (Product > Test), or from the command line:

```bash
xcodebuild -project BasicTemplate.xcodeproj -scheme BasicTemplate -destination 'platform=iOS Simulator,name=iPhone 17 Pro' test -only-testing:BasicTemplateTests
```

```bash
xcodebuild -project BasicTemplate.xcodeproj -scheme BasicTemplate -destination 'platform=iOS Simulator,name=iPhone 17 Pro' test -only-testing:BasicTemplateUITests -parallel-testing-enabled NO
```

Use any simulator you have installed in place of iPhone 17 Pro. UI tests run more reliably with parallel testing off.

To rename the app itself, change the project, target, scheme and source folder names from `BasicTemplate` to yours, along with the bundle IDs, the display name (`INFOPLIST_KEY_CFBundleDisplayName`) and `@testable import BasicTemplate` in the tests. Or ask an AI assistant to do it, using the prompt in [`sample_project_playbook.md`](sample_project_playbook.md).

## Using it from another project

The template is meant to be a reference, not something you fork. [`sample_project_playbook.md`](sample_project_playbook.md) has a prompt you paste into an AI coding assistant from your own project. The assistant then copies only the pieces your app needs, renames them to fit, keeps the license headers, builds and runs your tests.

## Project structure

```
BasicTemplate/
├── AppRoot/              App entry point, dependency registration (registerAll), preview container
├── Coordinator/          AppCoordinator (the app's screens and routes), CoordinatorView, ChildCoordinatorScreen
├── Core/
│   ├── MVVM-C/           Screen, ViewModel and coordinator protocols, navigation stack
│   ├── Injection/        InjectableContainer, @InjectableProperty
│   ├── Errors/           AppError
│   └── State/            LoadState
├── Models/               AppModel (app lifecycle), AppDataStore (shared data)
├── Services/             UserDefaultsService, UserDefaultKeys
├── Utils/                Logger
├── ViewsAndViewModels/   One folder per screen (Home/)
├── Doc/                  Guides
└── Misc/                 Assets
Examples/                 Playbooks for example apps built from the template
Config/                   Debug and Release build settings, Info.plist
Unit Tests/               Swift Testing unit tests
UI Tests/                 XCTest UI tests
```

## Documentation

| Document | What it is for |
|----------|----------------|
| [`sample_project_playbook.md`](sample_project_playbook.md) | Prompt for using this template from another project |
| [`Examples/RecipeBox_playbook.md`](Examples/RecipeBox_playbook.md) | Spec an AI assistant follows to build the example recipe app |
| [`AI_INTEGRATION_GUIDE.md`](BasicTemplate/Doc/AI_INTEGRATION_GUIDE.md) | Starting point: rules, which guide to read for which task, prompts |
| [`AI_ARCHITECTURE_AND_STANDARDS.md`](BasicTemplate/Doc/AI_ARCHITECTURE_AND_STANDARDS.md) | Architecture, folder rules, coding style, where new code goes, checklists |
| [`COORDINATOR_GUIDE.md`](BasicTemplate/Doc/COORDINATOR_GUIDE.md) | How navigation works, adding screens, child coordinators and services, shared data |
| [`PROTOCOL_AND_INTEGRATION_GUIDE.md`](BasicTemplate/Doc/PROTOCOL_AND_INTEGRATION_GUIDE.md) | The screen protocols and the four places a screen is registered |
| [`QUICK_REFERENCE.md`](BasicTemplate/Doc/QUICK_REFERENCE.md) | Copy-paste templates for a ViewModel, view, service and navigation |

## Adding a screen

1. Create a folder `BasicTemplate/ViewsAndViewModels/<Name>/` with `<Name>Screen.swift` and `<Name>ViewModel.swift`. Copy the structure of `Home/`.
2. Register it in `Coordinator/AppCoordinator.swift` in four places: a `ScreenId` case, `buildView`, `createViewModel` and a factory method that handles the screen's events.
3. Register any new service it uses in `registerAll()` (`AppRoot/InjectableContainer+Ext.swift`) and in `makePreview()` (`AppRoot/InjectableContainer+Preview.swift`).
4. Navigate to it from another ViewModel by sending an event that the coordinator handles, for example `navigate(to: .<name>)`.

[`PROTOCOL_AND_INTEGRATION_GUIDE.md`](BasicTemplate/Doc/PROTOCOL_AND_INTEGRATION_GUIDE.md) walks through each step.

## License

Licensed under the Apache License, Version 2.0. See [`LICENSE`](LICENSE).

Copyright 2026 Tai M. Chan
