# Playbook: build an app from a spec

This file tells an AI assistant **how** to build an app in this project from the iOS template at `<TEMPLATE_PATH>`. `spec.md`, in the same folder, says **what** to build. Nothing here is about one particular app.

## 1. Ground rules

1. **The spec decides what the app does.** The template decides how the code is organized, and this project's names, settings and code style win over the template's. A linked design decides how it looks. If they disagree, follow them in that order and report it.
2. **The template at `<TEMPLATE_PATH>` is read-only.** Write only in this project. If the template seems wrong or lacks something, solve it in this project and report it.
3. **Build only what the spec asks for,** and copy only the template pieces it needs. Keep this project's existing screens, settings and files unless the spec says otherwise.
4. **Build from the template and its guides,** not from the example apps in the template's repository.
5. Add no third-party packages.
6. **Never invent a result.** Report a test as passing only if you ran it.
7. Do not commit, push or install anything unless the user asks.

## 2. Prepare

1. Read `spec.md` completely. If `<TEMPLATE_PATH>` or `<BUNDLE_ID_PREFIX>` in this file is still a placeholder, ask the user for it.
2. Read this project: its name, folders, minimum iOS version, Swift language mode, concurrency settings, code style, app entry point, dependency registration and tests.
3. Read the template's `README.md` ("For AI assistants"), then `BasicTemplate/Doc/AI_INTEGRATION_GUIDE.md` and `AI_ARCHITECTURE_AND_STANDARDS.md`. Read `COORDINATOR_GUIDE.md` and the code in `BasicTemplate/Core/` and `BasicTemplate/Coordinator/` before planning navigation.
4. If the spec links to a design, save every frame it lists as an image, once, in a folder outside the repository, and work from those files.
5. Check that every file the spec refers to exists.
6. List the installed simulators: `xcrun simctl list devices available`. Refer to a simulator by ID, because names can repeat.
7. If `plan.md` already exists, do not start over: continue from its status column. If the spec has requirements the plan does not cover yet, add steps for them and stop for approval again (3.4).

## 3. Plan

### 3.1 Ask first

If something in the spec is missing, contradictory or impossible, ask the user, all questions at once. Settle small things yourself and list them in the plan as assumptions.

### 3.2 Choose the template pieces

Paths are under `BasicTemplate/`.

| Piece | What it is for | |
|---|---|---|
| `Core/MVVM-C/` | Screen and navigation protocols, navigation stack, child coordinators | Essential |
| `Core/Injection/` | `InjectableContainer` and `@InjectableProperty` | Essential |
| `AppRoot/` (`MainApp`, `InjectableContainer+Ext` with `registerAll`, `+Preview`) | Startup and registration | Essential |
| `Coordinator/` | `AppCoordinator`, `CoordinatorView`, `ChildCoordinatorScreen`: the app's routes and flows | Essential |
| `Utils/Logger.swift` | Logging with privacy levels | Essential |
| `Services/UserDefaultsService.swift`, `UserDefaultKeys.swift` | Saved settings | If the app saves settings |
| `Models/AppDataStore.swift` | In-memory data shared between screens | Optional |
| `Models/AppModel.swift` | App lifecycle events | Optional |
| `Core/Errors/AppError.swift` | One error type for screens | Optional |
| `Core/State/LoadState.swift` | Loading, loaded and failed states (needs `AppError`) | Optional |
| `ViewsAndViewModels/Home/` | Empty screen: copy its structure for the first screen | Optional |
| `Unit Tests/BasicTests.swift`, `ChildCoordinatorTests.swift` | Examples of ViewModel, container and child coordinator tests | Optional |

### 3.3 Write `plan.md`

Keep it to about two pages. It has numbered sections:

1. **Assumptions,** and anything the template does not offer that the app needs, with how you will solve it.
2. **Template pieces:** which ones you copy and which you skip, and why.
3. **Design:** the screens and who navigates to what, the services and shared data, and the shared look (colors, reusable views).
4. **Steps:** a table with number, what it builds, the requirements it covers, and status (`todo`, `done`). Step 1 is always setup (section 4). Put what others depend on first: models, services, shared views and navigation, then the screens.
5. **Coverage:** every requirement number in the spec, with the step that builds it and how it is checked (unit test, UI test, screenshot or reading the code).
### 3.4 Stop for approval

Show the user a short summary of the plan and wait. **Build nothing before the user approves.** If they ask for changes, update `plan.md` and ask again.

## 4. Setup (always step 1)

1. **A new app:** copy `BasicTemplate.xcodeproj`, `BasicTemplate/` without `Doc/`, `Config/`, `Unit Tests/`, `UI Tests/` and `LICENSE` into this project's folder. Skip `xcuserdata/`. Then remove the optional pieces the plan skips.
   **An existing project:** copy only the pieces the plan chose. Add their registrations to this project's own registration and app entry point; if it has none, use the template's. Leave out code that refers to a skipped piece, such as its `registerAll()` line.
2. Rename to this project's names: every `BasicTemplate` (project, targets, scheme, folders, `@testable import`, file headers), `com.example.basictemplate` (bundle IDs and the logger's fallback subsystem) becomes `<BUNDLE_ID_PREFIX>.<app name in lowercase>`, and `Basic Template` becomes the app's display name. The test targets' bundle IDs end in `.tests` and `.uitests`.
3. Rename or remove the placeholder settings key (`hasSeenWelcome`) and the Home screen, and replace Home's placeholder text.
4. License: the template is Apache License 2.0. On every file copied or adapted from it, keep the copyright and `SPDX-License-Identifier` lines; you may change the file name line and add this project's own line above them. Files written from scratch get this project's usual header. Add the template's `LICENSE` text to this project if it is not there, for example as a third-party notice.
5. Apply the spec's device, orientation and appearance settings.

Done when the app builds, its tests pass, and a search for `BasicTemplate`, `basictemplate`, `Basic Template` and `com.example` finds nothing.

## 5. Build

1. Build the steps in the plan's order.
2. Follow the template's rules (its `README.md`, "For AI assistants") and the guides for each kind of change: a screen, a service, a child coordinator.
3. Each step includes the unit tests for its code.
4. After each step, build, run the whole test suite and fix what fails before the next step. Update the status in `plan.md` and tell the user in one or two lines.

If a step fails three times, stop and ask the user.

## 6. Building and testing

1. Run tests with parallel testing off and save the result:

   ```bash
   xcodebuild test -project <App>.xcodeproj -scheme <App> -destination 'platform=iOS Simulator,id=<id>' -resultBundlePath <new path>.xcresult -parallel-testing-enabled NO
   xcrun xcresulttool get test-results summary --path <path>.xcresult
   ```

   Take the counts from the second command. The "Executed N tests" line of the first leaves out Swift Testing tests.
2. Fix every compiler warning in the code you added, including warnings that come from the template.
3. Tests do not use the network, the real clock or the app's saved data. Pass in a fake, a fixed date or a separate store.
4. Give controls stable accessibility identifiers, and use those in UI tests, not positions or visible text.
5. UI tests set the orientation and do not depend on data left by earlier runs.
6. Leave no build, test or waiting command running when you finish.

## 7. Final check

1. Run the whole suite from a clean build, and build the Release configuration. There must be no compiler warnings.
2. Go through the coverage table in `plan.md`. Every requirement needs code and the check that was planned for it.
3. Run the app and take a screenshot of every screen. If there is a design, compare each with its frame and fix clear differences.
4. Search for leftovers: the template's names, placeholders, `print(`, unfinished notes and unused files.
5. Check that nothing in `<TEMPLATE_PATH>` changed.

## 8. Report

Keep it short. Give:

1. Whether the app is done, with the test counts and the device used.
2. Any requirement that is not met or could not be checked, by number.
3. What was copied from the template, what was renamed, and which pieces were skipped and why.
4. Assumptions and choices the user may want to change.
5. What was unclear, wrong or missing in this playbook, the spec and the template.
