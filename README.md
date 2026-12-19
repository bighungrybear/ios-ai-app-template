# iOS App Template (Basic)

A minimal SwiftUI starter for iOS apps. It uses MVVM-C (Model, View, ViewModel, Coordinator), a coordinator for navigation and a small built-in dependency container. It has no third-party packages.

Use it to start a new app, or as a reference that an AI assistant copies from into an existing project (see [Using it from another project](#using-it-from-another-project)).

## What's included

- **One Home screen** that shows the two kinds of app state below and how a screen is put together.
- **Navigation:** an `AppCoordinator` that owns the navigation stack, sheets and full-screen covers. ViewModels send events and the coordinator navigates. A flow such as onboarding can have its own child coordinator, shown as a sheet or full-screen cover.
- **Dependency injection:** `InjectableContainer` and `@InjectableProperty`. Everything is registered in one place (`registerAll()`), and previews and tests use their own container.
- **Shared data:** `AppDataStore`, in-memory data that several screens read and change while the app runs.
- **Saved settings:** `UserDefaultsService` with typed keys, plus in-memory debug flags in debug builds.
- **Errors and loading:** `AppError` (one error type for screens) and `LoadState` (idle, loading, loaded, failed).
- **Logging:** `Logger` on top of OSLog, private by default.
- **Tests:** Swift Testing unit tests and XCTest UI tests.
- **Guides for AI assistants:** architecture rules and step-by-step guides in `BasicTemplate/Doc/`, and `CLAUDE.md`.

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
Config/                   Debug and Release build settings, Info.plist
Unit Tests/               Swift Testing unit tests
UI Tests/                 XCTest UI tests
```

## Documentation

| Document | What it is for |
|----------|----------------|
| [`CLAUDE.md`](CLAUDE.md) | Short rules and file map for AI assistants. Read first |
| [`sample_project_playbook.md`](sample_project_playbook.md) | Prompt for using this template from another project |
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
