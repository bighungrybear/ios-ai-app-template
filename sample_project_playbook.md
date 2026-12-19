# Sample Project Playbook

This template is a **reference**, not something to fork. You point an AI assistant at it from your own project, and it copies only the pieces your app needs and renames them to fit.

## 1. How to use

1. Open **your own project** in an AI coding assistant (Claude Code, Cursor, Copilot and the like) that can also read this template's folder.
2. Copy the prompt below and replace the `<...>` placeholders.
3. Paste it, then review the list of what was copied, renamed and skipped.

| Placeholder | Example |
|-------------|---------|
| `<TEMPLATE_PATH>` | `~/Templates/BasicTemplate` |
| `<APP_NAME>` | `Recipes` (your project's module name) |
| `<BUNDLE_ID_PREFIX>` | `com.yourcompany` |
| `<WHAT_YOU_NEED>` | `navigation and DI, saved settings, a recipe list as the first screen` |

## 2. The prompt

```text
Use the iOS template at <TEMPLATE_PATH> as a read-only reference for this project, <APP_NAME>.
Never modify anything in <TEMPLATE_PATH>.

What I need: <WHAT_YOU_NEED>

1. Read this project first: its name, folders, minimum iOS version, Swift language mode and concurrency
   settings, and code style. Everything you add must match them. Then read README.md and
   BasicTemplate/Doc/AI_ARCHITECTURE_AND_STANDARDS.md in the template.

2. Copy only what this project needs. Template pieces (paths under BasicTemplate/):

   | Piece | What it is for | |
   |---|---|---|
   | Core/MVVM-C/ | Screen and navigation protocols, navigation stack, child coordinators | Essential |
   | Core/Injection/ | InjectableContainer and @InjectableProperty | Essential |
   | AppRoot/ (MainApp, InjectableContainer+Ext with registerAll, +Preview) | Startup and registration | Essential |
   | Coordinator/ | AppCoordinator, CoordinatorView, ChildCoordinatorScreen: the app's routes and flows | Essential |
   | Utils/Logger.swift | Logging with privacy levels | Essential |
   | Services/UserDefaultsService.swift, UserDefaultKeys.swift | Saved settings | Essential if the app saves settings |
   | Models/AppDataStore.swift | In-memory data shared between screens | Optional |
   | Models/AppModel.swift | App lifecycle events | Optional |
   | Core/Errors/AppError.swift | One error type for screens | Optional |
   | Core/State/LoadState.swift | Loading, loaded and failed states (needs AppError) | Optional |
   | ViewsAndViewModels/Home/ | Empty screen: copy its structure for your first screen | Optional |
   | Doc/ guides | Architecture rules for AI assistants | Optional |
   | Unit Tests/BasicTests.swift, ChildCoordinatorTests.swift | Examples of ViewModel, container and child coordinator tests | Optional |

   If you leave a piece out, also leave out the code that refers to it (its registerAll() line, for example).

3. Fit it into this project instead of replacing what is here. Add registrations to this project's
   own registration and app entry point; if it has none, use the template's. Keep this project's
   existing screens, settings and files unless I ask otherwise.

4. Rename to this project's names: every "BasicTemplate" (module, folders, @testable import, comments),
   "com.example.basictemplate" (bundle IDs and the Logger subsystem fallback) becomes
   <BUNDLE_ID_PREFIX>.<app name in lowercase>, and "Basic Template" becomes this app's display name.
   Rename the placeholder settings key (hasSeenWelcome) and the Home screen to what this app needs,
   and replace Home's placeholder text. Then search this project for BasicTemplate, basictemplate, "Basic Template",
   com.example, HomeScreen and hasSeenWelcome, and fix anything left.

5. License: the template is Apache License 2.0. On every file you copy or adapt from it, keep its
   copyright and SPDX-License-Identifier header lines (you may change the file name line and add this
   project's own line above them). Files you write from scratch get this project's usual header.
   Add the template's LICENSE text to this project if it doesn't already include it, for example
   as a third-party notice.

6. Add no third-party packages.

7. Build and run this project's tests on an iPhone simulator and fix what fails. Then list what you
   copied, what you renamed, and which template pieces you skipped and why.
```

## 3. Adding a piece later

Run the same prompt with `<WHAT_YOU_NEED>` set to the one piece, for example `error handling and loading states for the recipe list`.
