# iOS App Template (Basic)

**Version 1.0**

A SwiftUI foundation for AI coding assistants to build iOS apps on.

Ask an AI assistant to build an iOS app from nothing and it will usually get something running, but the code tends to be sloppy: logic inside views, navigation spread across screens, services created wherever they happen to be needed, and a different pattern on every screen. The first few screens look fine. Then each new feature, screen and fix piles onto the last, and the app turns into spaghetti that is hard to change, hard to test and hard for the next AI session to understand.

I'm sharing this template so the assistant starts from a solid architecture instead. It uses MVVM-C (Model, View, ViewModel, Coordinator): views only display, ViewModels hold the logic, a coordinator owns navigation, and a small built-in dependency container connects them. The structure forces the assistant to write modular code: each screen is its own folder with a View and a ViewModel, each service sits behind a protocol, and pieces reach each other only through events and the container. A feature can then be added, replaced or removed without touching the rest of the app. Written rules and guides tell the assistant where each new piece of code goes, so the twentieth screen is built the same way as the first, and every ViewModel can be tested on its own.

This is a template, not a library. You don't add it to your app as a dependency; the app starts as a copy of it, or an assistant copies the pieces it needs, and from then on the code is yours to change.

It is called Basic because it holds only what every scalable, testable app needs. It leaves out a database, networking and other service frameworks, and has no third-party packages. Later versions will offer those as optional Swift packages (Swift Package Manager) that an app includes only when it needs them. Until then, an app adds its own as a service in `Services/`, behind a protocol. The BJJ Drill Sergeant example does this to save its data as JSON files.

There are two ways to use it:

- **Start a new app from it:** open it, rename it and build on it (see [Getting started](#getting-started)).
- **Build from your own project:** give an AI assistant a spec and a playbook, and it copies what your app needs from the template (see [Using it from another project](#using-it-from-another-project)).

Two finished apps built this way are in [Examples](#examples).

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
- **A sample playbook and two example apps:** [`sample_project_playbook.md`](sample_project_playbook.md) to copy into your own project, and the specs, playbooks and finished code of Recipe Box and BJJ Drill Sergeant (see [Examples](#examples)).

## For AI assistants

Read this section before changing code, then [`AI_INTEGRATION_GUIDE.md`](BasicTemplate/Doc/AI_INTEGRATION_GUIDE.md) (how to add screens and services, and which doc to read for what) and [`AI_ARCHITECTURE_AND_STANDARDS.md`](BasicTemplate/Doc/AI_ARCHITECTURE_AND_STANDARDS.md) (architecture, conventions, logging, build configuration). Start from this template and add only what the app needs. To build an app from a spec, follow the playbook the user gives you, usually one based on [`sample_project_playbook.md`](sample_project_playbook.md).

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

To rename the app itself, change the project, target, scheme and source folder names from `BasicTemplate` to yours, along with the bundle IDs, the display name (`INFOPLIST_KEY_CFBundleDisplayName`) and `@testable import BasicTemplate` in the tests. Or have an AI assistant do it by following section 4 of [`sample_project_playbook.md`](sample_project_playbook.md).

## Using it from another project

You don't have to start inside the template. Keep it in its own folder and give an AI coding assistant two files in your own project: a spec that says what to build, and a playbook that says how to build it from this template. This works for a new app and for adding features to an app you already have.

[`sample_project_playbook.md`](sample_project_playbook.md) is the starting point for your playbook: copy it into your project, fill in its placeholders and change what does not fit. It is written for one assistant working in your own project, either on a new app or an existing one. Following it, the assistant reads your project and the template, writes a plan and waits for your approval. It then copies and renames only the pieces your app needs, keeps the license headers, builds step by step with tests, checks the result against the spec and reports.

To use it:

1. Write `spec.md` in your project. Number every requirement (R1.1, R1.2, and so on) so the plan, tests and report can refer to them. For a small addition, a few numbered lines are enough. For a new app, include:
   - the app's display name and project name;
   - device, orientation, appearance and minimum iOS version;
   - each screen: what it shows, what each control does, and where it leads;
   - what is saved, and whether the app uses the network;
   - a link to the design, if there is one, with the frame for each screen;
   - any files the app needs, such as images, and where they are.

   [`Example_1/spec.md`](Example_1/spec.md) and [`Example_2/spec.md`](Example_2/spec.md) are example specs.
2. Copy `sample_project_playbook.md` next to it as `playbook.md` and replace its placeholders. Change any rule that does not fit your project, for example to allow a package. [`Example_1/playbook.md`](Example_1/playbook.md) is a filled-in copy.

   | Placeholder | What it is | Example |
   |-------------|------------|---------|
   | `<TEMPLATE_PATH>` | Where this template's folder is on your Mac | `~/Templates/iOS App Template` |
   | `<BUNDLE_ID_PREFIX>` | Your reverse domain; the bundle ID becomes this plus the app name in lowercase | `com.yourcompany` |

3. Open your project in an AI coding assistant (Claude Code, Cursor, Copilot and the like) that can also read the template's folder, and send:

   ```text
   Build spec.md by following playbook.md. Stop for my approval after the plan.
   ```

4. The assistant may ask questions first, then writes `plan.md` and stops. Check its assumptions, which template pieces it copies or skips, the order of the steps, and that every requirement appears in its coverage table. Reply with changes, or approve.
5. At the end, read its report: test counts, any requirement not met, what it copied and renamed, and what was unclear. The assistant does not commit; review the changes and commit them yourself.

Keep `plan.md`: it records progress. To add something later, add numbered requirements to the spec and send the same prompt. The assistant adds steps for them to the plan and stops for approval again.

For an app large enough to split among several sub-agents working at once, base your playbook on [`Example_2/playbook.md`](Example_2/playbook.md) instead; it built BJJ Drill Sergeant.

## Examples

Each example has the spec it was built from, the playbook that built it and the finished app. Open the app's `.xcodeproj` and run it on an iPhone simulator.

| Example | What it shows | Spec and playbook | App |
|---------|---------------|-------------------|-----|
| **Recipe Box** | A small app: a recipe list, a detail screen, and a cooking flow in a child coordinator that can open as a sheet, a full-screen cover or an overlay. One assistant builds it. | [`Example_1/spec.md`](Example_1/spec.md), [`Example_1/playbook.md`](Example_1/playbook.md) | `Example_1/RecipeBox/` |
| **BJJ Drill Sergeant** | A larger app: tabs, data saved on the device, a profile, a workout log and a Figma design. Several sub-agents build it at once. | [`Example_2/spec.md`](Example_2/spec.md), [`Example_2/playbook.md`](Example_2/playbook.md) | `Example_2/BJJDrillSergeant/` |

To watch the process yourself, open this repository in an AI assistant and send `Build Example_1/spec.md by following Example_1/playbook.md. Stop for my approval after the plan.` It builds a fresh copy of Recipe Box in `Example_1/MyRecipeBox/` and leaves the finished one alone. [`Example_2/plan.md`](Example_2/plan.md) is the plan the assistant wrote and followed for BJJ Drill Sergeant.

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
Example_1/                Recipe Box: a finished example app, its spec and the sample playbook filled in
Example_2/                BJJ Drill Sergeant: a larger example app, its spec and a playbook for any app
Config/                   Debug and Release build settings, Info.plist
Unit Tests/               Swift Testing unit tests
UI Tests/                 XCTest UI tests
```

## Documentation

| Document | What it is for |
|----------|----------------|
| [`sample_project_playbook.md`](sample_project_playbook.md) | Starting point for your own playbook: how one AI assistant builds an app from a spec and this template in your project |
| [`Example_1/spec.md`](Example_1/spec.md) | Spec of the example recipe app, with numbered requirements |
| [`Example_1/playbook.md`](Example_1/playbook.md) | `sample_project_playbook.md` filled in to build the recipe app inside this repository |
| [`Example_2/spec.md`](Example_2/spec.md) | Spec of a larger example app with tabs, saved data and a Figma design |
| [`Example_2/playbook.md`](Example_2/playbook.md) | Complete playbook that plans and builds any app from a spec with several sub-agents at once; it built BJJ Drill Sergeant |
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

For example, to add a Settings screen that Home opens with a button, after creating `Settings/` by copying `Home/`:

```swift
// HomeViewModel.swift: the ViewModel says what happened, not where to go.
enum Event {
    case openSettings
}

func settingsTapped() {
    eventSubject.send(.openSettings)
}

// HomeScreen.swift: the view only calls its ViewModel.
Button("Settings") { viewModel.settingsTapped() }

// AppCoordinator.swift: the coordinator decides where to go.
enum ScreenId: String, ScreenIdentifiable {
    case home
    case settings
    // ...
}

// in buildView(viewModel:)
case .settings:
    SettingsScreen<ScreenId>.from(viewModel: viewModel)

// in createViewModel(for:)
case .settings:
    return createSettingsViewModel()

private func createHomeViewModel() -> HomeViewModel<ScreenId> {
    var viewModel = HomeViewModel<ScreenId>(screenId: .home)
    subscribeToViewModelEvents(&viewModel) { [weak self] event in
        switch event {
        case .openSettings:
            self?.navigate(to: .settings)
        }
    }
    return viewModel
}

private func createSettingsViewModel() -> SettingsViewModel<ScreenId> {
    SettingsViewModel<ScreenId>(screenId: .settings)
}
```

Use `presentSheet(to:)` or `presentFullCover(to:)` in place of `navigate(to:)` to show the screen modally. A screen that needs data to open, such as a recipe's detail screen, gets it through its factory method and is shown with `push(_:)`; Recipe Box does this. [`PROTOCOL_AND_INTEGRATION_GUIDE.md`](BasicTemplate/Doc/PROTOCOL_AND_INTEGRATION_GUIDE.md) walks through each step.

## Adding a service

Anything that talks to the outside world (the network, files, a database, the system) is a service: a protocol, a class that implements it, and one registration. ViewModels depend on the protocol, so tests and previews can swap in a fake.

```swift
// Services/NotesService.swift
protocol NotesServiceProtocol {
    func loadNotes() async throws -> [String]
}

final class NotesServiceImpl: NotesServiceProtocol {
    func loadNotes() async throws -> [String] {
        // Read from a file, a database or the network.
        []
    }
}

// AppRoot/InjectableContainer+Ext.swift, in registerAll()
store(NotesServiceImpl() as NotesServiceProtocol)

// AppRoot/InjectableContainer+Preview.swift, in makePreview()
container.store(NotesServiceImpl() as NotesServiceProtocol)

// Any ViewModel that needs it
@ObservationIgnored
@InjectableProperty private var notesService: NotesServiceProtocol
```

In tests, register a fake that conforms to the same protocol. [`COORDINATOR_GUIDE.md`](BasicTemplate/Doc/COORDINATOR_GUIDE.md) and [`QUICK_REFERENCE.md`](BasicTemplate/Doc/QUICK_REFERENCE.md) have more service examples.

## Versions

- **1.0** (December 2026): first release. MVVM-C with coordinators and child coordinators, dependency injection, shared data, saved settings, errors and loading state, logging, tests, guides for AI assistants, a sample playbook and two example apps.

Planned: optional Swift packages for a database, networking and other common services.

## License

Licensed under the Apache License, Version 2.0. See [`LICENSE`](LICENSE).

Copyright 2026 Tai M. Chan
