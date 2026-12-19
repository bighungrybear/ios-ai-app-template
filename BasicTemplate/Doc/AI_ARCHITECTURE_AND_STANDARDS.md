//
//  AI_ARCHITECTURE_AND_STANDARDS.md
//  iOS App Template (Basic)
//
//  Master architecture, design patterns, and coding standards for AI-assisted development.
//

# AI Architecture & Coding Standards

> **Audience:** AI assistants (Cursor, Copilot, etc.) and human developers extending this template.
> **Purpose:** Single source of truth for how this iOS app is structured, why it is structured that way, and how to write code that fits.

---

## Table of Contents

1. [Project Identity](#1-project-identity)
2. [Architecture Overview (MVVM-C)](#2-architecture-overview-mvvm-c)
3. [Layer Responsibilities](#3-layer-responsibilities)
4. [Directory Map & Module Boundaries](#4-directory-map--module-boundaries)
5. [Core Design Patterns](#5-core-design-patterns)
6. [Dependency Injection](#6-dependency-injection)
7. [Navigation & Event Flow](#7-navigation--event-flow)
8. [Coding Style & Conventions](#8-coding-style--conventions)
9. [Where to Put New Code (Decision Tree)](#9-where-to-put-new-code-decision-tree)
10. [Service & API Patterns](#10-service--api-patterns)
11. [State Management Rules](#11-state-management-rules)
12. [Logging & Debugging](#12-logging--debugging)
13. [Testing Conventions](#13-testing-conventions)
14. [Anti-Patterns (Never Do)](#14-anti-patterns-never-do)
15. [Checklists](#15-checklists)

---

## 1. Project Identity

| Property | Value |
|----------|-------|
| Platform | iOS (SwiftUI) |
| Architecture | **MVVM-C** — Model · View · ViewModel · **Coordinator** |
| DI System | Custom `InjectableContainer` + `@InjectableProperty` |
| Observation | Swift `@Observable` macro (iOS 17+) |
| Async | Swift Concurrency (`async`/`await`) |
| Navigation | `NavigationStack` + custom `ObservablePath` |
| Entry Point | `AppRoot/MainApp.swift` → `CoordinatorView` |

This is a **template project**. Every new feature must follow existing patterns exactly so generated code is interchangeable with hand-written code.

---

## 2. Architecture Overview (MVVM-C)

```
┌──────────────────────────────────────────────────────────────────┐
│                         MainApp.swift                            │
│  • Registers dependencies (InjectableContainer.registerAll)      │
│  • Creates AppCoordinator                                        │
│  • Wraps root in CoordinatorView                                 │
└────────────────────────────┬─────────────────────────────────────┘
                             │
                             ▼
┌──────────────────────────────────────────────────────────────────┐
│                      CoordinatorView                             │
│  • NavigationStack bound to ObservablePath.pathIdStack           │
│  • Injects coordinator via @Environment(\.coordinator)         │
│  • Handles sheets & fullScreenCovers                             │
└────────────────────────────┬─────────────────────────────────────┘
                             │
                             ▼
┌──────────────────────────────────────────────────────────────────┐
│                      AppCoordinator                              │
│  • Owns ObservablePath (navigation stack)                        │
│  • Creates ViewModels via factory methods                        │
│  • Subscribes to ViewModel events → performs navigation          │
│  • Maps ScreenId → View via buildView()                          │
└──────────┬─────────────────────┬─────────────────────┬───────────┘
           │                     │                     │
           ▼                     ▼                     ▼
    ┌─────────────┐       ┌─────────────┐       ┌─────────────┐
    │  ViewModel  │       │  ViewModel  │       │  ViewModel  │
    │  (Screen A) │       │  (Screen B) │       │  (Screen C) │
    └──────┬──────┘       └──────┬──────┘       └──────┬──────┘
           │                     │                     │
           ▼                     ▼                     ▼
    ┌─────────────┐       ┌─────────────┐       ┌─────────────┐
    │    View     │       │    View     │       │    View     │
    │  (Screen A) │       │  (Screen B) │       │  (Screen C) │
    └─────────────┘       └─────────────┘       └─────────────┘
           │                     │                     │
           └─────────────────────┴─────────────────────┘
                                 │
                                 ▼
                    ┌────────────────────────┐
                    │  Services / AppModel   │
                    │  (Business Logic)      │
                    └────────────────────────┘
```

### Separation of Concerns

| Layer | Owns | Must NOT Own |
|-------|------|--------------|
| **View** | UI layout, user input forwarding, `@State` ViewModel binding | Navigation, business logic, direct service calls |
| **ViewModel** | Screen state, user action handling, event emission | Navigation decisions, UIKit/SwiftUI layout details |
| **Coordinator** | Navigation stack, ViewModel lifecycle, event → route mapping | Business logic, UI rendering |
| **Service** | Persistence, platform APIs, reusable business operations | UI state, navigation |
| **AppModel** | Cross-screen shared state (auth, subscription, global flags) | Screen-specific state, heavy business logic |
| **Model** | Pure data types, enums, value objects | Side effects |

---

## 3. Layer Responsibilities

### Views (`ViewsAndViewModels/{ScreenName}/`)

- Conform to `ScreenView` protocol
- Store ViewModel as `@State private var viewModel`
- Forward user gestures to ViewModel methods
- Bind UI to ViewModel properties
- Call `viewModel.refresh()` in `.onAppear` when needed
- **Never** call `coordinator.navigate(...)` directly for screen-to-screen flow — emit events via ViewModel instead
- May use `@Environment(\.coordinator)` only for exceptional cases (e.g., debug tooling)

### ViewModels (`ViewsAndViewModels/{ScreenName}/`)

- Conform to `ScreenViewModel` protocol
- Marked `@Observable final class`
- Generic over `ScreenId: ScreenIdentifiable`
- Emit navigation intents via `eventSubject.send(.someEvent)` — never navigate directly
- Inject dependencies via `@InjectableProperty` (marked `@ObservationIgnored`)
- Expose AppModel state as computed properties when the View needs reactive updates
- Own screen-local `@Observable` state (loading flags, form fields, lists)

### Coordinator (`Coordinator/AppCoordinator.swift`)

- Single place for all route definitions (`ScreenId` enum)
- Factory methods create ViewModels and subscribe to their events
- `buildView(viewModel:)` maps ViewModels to Views
- All navigation goes through `CoordinatorProtocol` methods
- A flow with its own start and end (onboarding, sign in) can have a child coordinator with its own `ScreenId`, presented as a sheet or full screen cover (see COORDINATOR_GUIDE.md, Child Coordinators)

### Services (`Services/`)

- Protocol + implementation pattern (`MyServiceProtocol` + `MyServiceImpl`)
- Registered in `InjectableContainer+Ext.swift`
- Stateless or singleton; thread-safe where needed
- Use `Logger` for diagnostics
- Network calls belong in a service, never in a ViewModel or View

### AppModel (`Models/AppModel.swift`)

- App lifecycle state (`isActive`) and events
- Screen-specific data belongs in that screen's ViewModel
- Publishes typed `AppLifecycleEvent` values via `lifecyclePublisher` (fed by `scenePhase` in MainApp) — do not use stringly named `NotificationCenter` posts

### AppDataStore (`Models/AppDataStore.swift`)

- `@Observable` data that **several screens** read and change while the app runs
- In memory only: lost when the app quits. Save anything that must survive with `UserDefaultsService`
- Keep it lean — screen-specific data belongs in that screen's ViewModel

---

## 4. Directory Map & Module Boundaries

```
BasicTemplate/
├── AppRoot/                          # Application bootstrap
│   ├── MainApp.swift                 # @main entry, DI registration, scene lifecycle
│   ├── AppDelegate.swift             # UIKit delegate hooks
│   ├── InjectableContainer+Ext.swift # Dependency registration (registerAll)
│   └── InjectableContainer+Preview.swift # Container for previews and tests
│
├── Coordinator/                      # Navigation layer
│   ├── AppCoordinator.swift          # ScreenId enum, factories, buildView
│   ├── CoordinatorView.swift         # NavigationStack root wrapper
│   ├── CoordinatorEnvironment.swift  # @Environment(\.coordinator) key
│   └── ChildCoordinatorScreen.swift  # Shows a child coordinator's flow
│
├── Core/
│   ├── MVVM-C/                       # Architecture protocols & infrastructure
│   │   ├── CoordinatorProtocol.swift # Navigation interface + default impls
│   │   ├── ChildCoordinatorProtocol.swift  # Coordinator that runs a flow for a parent
│   │   ├── ChildCoordinatorViewModel.swift # The parent's ViewModel for a flow
│   │   ├── ObservablePath.swift      # Navigation stack state
│   │   ├── ScreenView.swift          # View protocol + .from() factory
│   │   ├── ScreenViewModel.swift     # ViewModel protocol
│   │   └── ScreenIdViewModel.swift   # Placeholder VM for static screens
│   ├── Injection/                    # DI infrastructure
│   │   ├── InjectableContainer.swift # Registry + resolve
│   │   └── InjectableProperty.swift  # @InjectableProperty wrapper
│   ├── Errors/AppError.swift         # The one error type screens see
│   └── State/LoadState.swift         # Loading / loaded / failed for async screens
│
├── Models/                           # Data models & shared state
│   ├── AppModel.swift                # App lifecycle events
│   └── AppDataStore.swift            # In-memory data shared between screens
│
├── Services/                         # Business logic & platform adapters
│   ├── UserDefaultsService.swift     # Settings saved on the device
│   └── UserDefaultKeys.swift         # Typed UserDefaults keys + debug flag defaults
│
├── ViewsAndViewModels/               # Feature screens (one folder per screen)
│   └── Home/
│       ├── HomeScreen.swift
│       └── HomeViewModel.swift
│
├── Utils/
│   └── Logger.swift                  # OSLog wrapper
│
└── Doc/                              # Architecture documentation (READ BEFORE CODING)
    ├── AI_INTEGRATION_GUIDE.md       # ← AI entry point
    ├── AI_ARCHITECTURE_AND_STANDARDS.md  # ← This document
    ├── COORDINATOR_GUIDE.md
    ├── PROTOCOL_AND_INTEGRATION_GUIDE.md
    └── QUICK_REFERENCE.md
```

### Folder Rules

| Rule | Detail |
|------|--------|
| One folder per screen | `ViewsAndViewModels/ProfileScreen/` contains both View and ViewModel |
| No loose screen files | Never put `{Screen}ViewModel.swift` directly under `ViewsAndViewModels/` |
| Services are flat | All services live directly in `Services/`, not nested by feature |
| Core is framework-like | Do not put feature code in `Core/` — only reusable infrastructure |
| Utils are stateless | Pure helpers only; no singletons with business state |

---

## 5. Core Design Patterns

### 5.1 Coordinator Pattern

Navigation is **centralized** in `AppCoordinator`. ViewModels express intent; the coordinator executes it.

```swift
// ViewModel — expresses intent
func goToSettings() {
    eventSubject.send(.navigateToSettings)
}

// Coordinator factory — handles intent
subscribeToViewModelEvents(&viewModel) { [weak self] event in
    switch event {
    case .navigateToSettings:
        self?.navigate(to: .settings)
    case .dismissed:
        self?.navigateBack()
    }
}
```

### 5.2 Protocol-Oriented Factory (ScreenView)

Views are created from type-erased ViewModels via the `ScreenView.from(viewModel:)` factory:

```swift
// In AppCoordinator.buildView:
case .profile:
    ProfileScreen<ScreenId>.from(viewModel: viewModel)
```

This allows the coordinator to hold `[any ScreenViewModel]` while preserving type safety at the view boundary.

### 5.3 Event-Driven Navigation

```
User tap → View calls ViewModel method
         → ViewModel sends event via eventSubject
         → Coordinator receives via subscribeToViewModelEvents
         → Coordinator calls navigate(to:) / navigateBack() / presentSheet(to:)
         → ObservablePath updates pathIdStack
         → NavigationStack reacts → new screen appears
```

### 5.4 Dependency Injection (Service Locator)

```swift
// Registration (AppRoot/InjectableContainer+Ext.swift)
store(AppModel.shared)
store(AppDataStore())

// Consumption (ViewModel or Service)
@ObservationIgnored
@InjectableProperty private var appModel: AppModel
```

### 5.5 Protocol-Based Services

Every external-facing service should have a protocol for testability:

```swift
protocol UserDefaultsServiceProtocol {
    func bool(forKey key: UserDefaultKeys) -> Bool
    func set(_ value: Bool, forKey key: UserDefaultKeys)
}

final class UserDefaultsServiceImpl: UserDefaultsServiceProtocol { ... }
// Tests: UserDefaultsServiceImpl(userDefaults: UserDefaults(suiteName: "test")!)
```

### 5.6 Singleton + DI Hybrid

Shared instances use `nonisolated(unsafe) static let shared` and are registered in the container:

```swift
@Observable
final class AppModel {
    nonisolated(unsafe) static let shared = AppModel()
}
// Registered: store(AppModel.shared)
```

---

## 6. Dependency Injection

### Registration

All dependencies are registered once at startup in `InjectableContainer+Ext.registerAll()`:

```swift
func registerAll(defaults: UserDefaults = .standard) {
    store(UserDefaultsServiceImpl(userDefaults: defaults) as UserDefaultsServiceProtocol)
    store(AppModel.shared)
    store(AppDataStore())
    store(AppCoordinator())
    // Add new services here
}
```

Previews and tests use `InjectableContainer.makePreview()` / `preparePreview()` (`AppRoot/InjectableContainer+Preview.swift`), which registers the same services with a separate `UserDefaults` suite.

### Consumption Rules

| Context | Pattern |
|---------|---------|
| ViewModel | `@ObservationIgnored @InjectableProperty private var service: ServiceProtocol` |
| Service | `@ObservationIgnored @InjectableProperty private var dependency: DepProtocol` |
| MainApp | `@InjectableProperty private var appModel: AppModel` |

### Adding a New Service (3 Steps)

1. **Create** `Services/MyService.swift` with protocol + implementation
2. **Register** in `InjectableContainer+Ext.registerAll()`
3. **Inject** in ViewModel/Service via `@InjectableProperty`

```swift
// Step 1: Services/AnalyticsService.swift
protocol AnalyticsServiceProtocol {
    func track(event: String)
}

final class AnalyticsService: AnalyticsServiceProtocol {
    func track(event: String) { Logger.debug("[Analytics] \(event)") }
}

// Step 2: InjectableContainer+Ext.swift
store(AnalyticsService() as AnalyticsServiceProtocol)

// Step 3: ViewModel
@ObservationIgnored
@InjectableProperty private var analytics: AnalyticsServiceProtocol
```

---

## 7. Navigation & Event Flow

### ScreenId Enum

All destinations are defined in `AppCoordinator.ScreenId`:

```swift
enum ScreenId: String, ScreenIdentifiable {
    case home
    case profile
    case settings
}
```

- **Naming:** camelCase, descriptive, no abbreviations
- **Type:** Must be `String`-backed enum conforming to `ScreenIdentifiable`

### Navigation API

| Method | Use Case |
|--------|----------|
| `navigate(to:)` | Push onto navigation stack |
| `navigate(to:allowDuplicate:)` | Push even if already on that screen |
| `navigateBack()` | Pop current screen |
| `navigateBack(to:)` | Pop until reaching target screen |
| `navigateToRoot()` | Clear entire stack |
| `presentSheet(to:)` | Modal sheet |
| `presentFullCover(to:)` | Full-screen modal |
| `dismissSheet()` | Close sheet |
| `dismissFullCover()` | Close full cover |

### Event Enum Conventions

```swift
enum Event {
    case navigateToSettings    // Navigation forward
    case navigateBack          // Pop / dismiss
    case dismissed             // Generic dismiss (alias for navigateBack)
    case showError(String)     // Presentation events with associated values OK
}
```

- Events are **past-tense or imperative** verbs
- Navigation events start with `navigateTo` or `navigateBack` / `dismissed`
- Non-navigation events (show alert, toggle sheet) are allowed but handled in the coordinator factory

### AppCoordinator Integration (Required for Every Screen)

Modify `AppCoordinator.swift` in **exactly 4 places**:

1. `ScreenId` enum — add case
2. `buildView(viewModel:)` — map to view
3. `createViewModel(for:)` — map to factory
4. Factory method — create VM + subscribe to events

---

## 8. Coding Style & Conventions

### File Header

Every Swift file starts with the standard header:

```swift
//
//  FileName.swift
//  iOS App Template (Basic)
//
//  Brief description of purpose.
//
```

### Naming

| Element | Convention | Example |
|---------|-----------|---------|
| Screen folder | `{Name}Screen/` or `{Name}/` | `Home/`, `ProfileScreen/` |
| View struct | `{Name}Screen<ScreenId>` | `ProfileScreen<ScreenId>` |
| ViewModel class | `{Name}ViewModel<ScreenId>` | `ProfileViewModel<ScreenId>` |
| ScreenId case | camelCase | `.home`, `.profileScreen` |
| Event cases | camelCase, verb-based | `.navigateToSettings`, `.navigateBack` |
| Service protocol | `{Name}Protocol` | `UserDefaultsServiceProtocol` |
| Service impl | `{Name}Impl` or `{Name}` | `UserDefaultsServiceImpl` |
| DI registration | Store as protocol type | `store(X() as XProtocol)` |

### Class & Struct Modifiers

```swift
@Observable
final class MyViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel { ... }

struct MyScreen<ScreenId: ScreenIdentifiable>: ScreenView { ... }
```

- ViewModels: `@Observable final class`
- Views: `struct` conforming to `ScreenView`
- Services: `final class` (singleton or registered instance)
- Models: `struct` for value types, `final class` for reference/shared state

### MARK Sections (Required Order)

Use `// MARK: - SectionName` to organize files:

**ViewModel:**
```
// MARK: - Event
// MARK: - Properties
// MARK: - Dependencies
// MARK: - Init
// MARK: - Loading        (if applicable)
// MARK: - Public API
```

**View:**
```
// body property
// MARK: - ScreenView Conformance  (only if overriding .from())
```

**Service:**
```
// MARK: - Properties
// MARK: - Initialization
// MARK: - Public Methods
```

**Coordinator extension:**
```
// MARK: ViewModel Factory
// MARK: - ViewModel Factory Methods
```

### Property Wrappers

| Wrapper | Usage |
|---------|-------|
| `@State` | ViewModel binding in Views |
| `@Observable` | ViewModel and ObservablePath classes |
| `@ObservationIgnored` | Injected dependencies, Combine subjects, non-UI state |
| `@InjectableProperty` | DI resolution |
| `@Environment(\.coordinator)` | Rare — coordinator access from View |
| `@Environment(\.scenePhase)` | App lifecycle in MainApp |

### Swift Style Preferences

- Prefer `async/await` over completion handlers
- Prefer `guard` for early returns
- Use `[weak self]` in coordinator event handlers
- Use `defer { isLoading = false }` for loading state cleanup
- Convert errors to `AppError` with `AppError.map(_:)` before a ViewModel shows them
- Use `Logger` instead of `print()` everywhere (ObservablePath transitions log under the `Navigation` category)
- Use `#if DEBUG` for debug-only code paths
- Provide `#Preview` blocks on Views where practical

### Imports

| File Type | Imports |
|-----------|---------|
| ViewModel | `SwiftUI`, `Combine` |
| View | `SwiftUI` |
| Service | `Foundation` (+ domain frameworks) |
| Coordinator | `Foundation`, `SwiftUI`, `Combine` |

Do **not** import UIKit in Views unless absolutely necessary.

---

## 9. Where to Put New Code (Decision Tree)

```
Is it UI?
├── Yes → Is it a full screen?
│   ├── Yes → ViewsAndViewModels/{ScreenName}/
│   │         ├── {ScreenName}Screen.swift
│   │         └── {ScreenName}ViewModel.swift
│   │         + Register in AppCoordinator (4 places)
│   └── No → Reusable UI component?
│       ├── Used by 1 screen → keep in that screen's folder
│       └── Used by 2+ screens → consider ViewsAndViewModels/Shared/ or Components/
│
Is it navigation/routing?
├── Yes → Coordinator/AppCoordinator.swift
└── A flow with its own start and end, shown as a sheet or full screen cover
    → Coordinator/{Flow}Coordinator.swift (ChildCoordinatorProtocol)
      + Register in the parent (4 places, see COORDINATOR_GUIDE.md)

Is it business logic?
├── Used by 1 screen → ViewModel method
├── Used by 2+ screens → Services/
└── Network/API call → a service in Services/ (protocol + implementation)

Is it shared app data?
├── Yes, several screens, only while the app runs → Models/AppDataStore.swift
├── App lifecycle → Models/AppModel.swift
└── No, screen-local → ViewModel property

Is it persistence?
├── User prefs → Services/UserDefaultsService.swift (+ UserDefaultKeys)
├── Debug flag → UserDefaultKeys.flagDefault
└── More than settings (records, files, secrets) → add a service in Services/ behind a protocol

Is it infrastructure?
└── Core/ (only if truly reusable across projects)
```

---

## 10. Service & API Patterns

### Services

A service is a protocol plus an implementation in `Services/`, registered in `registerAll()`. When the app first needs a server, add an API client service there (it owns `URLSession`, the base URL and decoding) and keep ViewModels unaware of HTTP.

### Error Handling in ViewModels

Screens that load something hold a `LoadState` and let `LoadState.capture` map errors to `AppError`:

```swift
private(set) var profile: LoadState<Profile> = .idle

func load() async {
    profile = .loading
    profile = await LoadState.capture { try await profileService.load() }
}
```

For one-off actions, catch and show the mapped error:

```swift
do {
    try await profileService.save(profile)
} catch {
    let appError = AppError.map(error)
    Logger.logError(appError)
    errorMessage = appError.localizedDescription
}
```

### Build Configuration

Per-configuration values (a server address, a client key) go in `Config/Debug.xcconfig` and `Config/Release.xcconfig`, and reach the app through an Info.plist key (`Config/Info.plist`). Both files explain how.

---

## 11. State Management Rules

### State Ownership Matrix

| State Type | Owner | Example |
|------------|-------|---------|
| Pure view details (focus, a prompt, an expanded row) | View `@State` | `@State private var isEditing = false` |
| Form field values | ViewModel | `var name = ""` |
| Loaded data | ViewModel, as a `LoadState` | `private(set) var profile: LoadState<Profile>` |
| Data shared by several screens | `AppDataStore` (in memory) | `store.counter` |
| Navigation stack | Coordinator (ObservablePath) | `pathIdStack` |
| User preferences | UserDefaultsService | `userDefaultsService.bool(forKey:)` |
| Debug flags | UserDefaultsService (in-memory) | `UserDefaultKeys.flagDefault` |

### Observation Rules

- ViewModel properties that drive UI → **not** `@ObservationIgnored`
- Injected services → **always** `@ObservationIgnored`
- Combine subjects (`eventSubject`) → **always** `@ObservationIgnored`
- Expose AppDataStore fields as computed properties on ViewModel for SwiftUI reactivity

```swift
// Good — View observes through ViewModel computed property
// (`counter` is an example; declare your own fields in AppDataStore)
var counter: Int {
    store.counter
}
```

---

## 12. Logging & Debugging

Use the centralized `Logger` enum (`Utils/Logger.swift`):

```swift
Logger.debug("[ProfileViewModel] Loading profile for user")
Logger.info("App became active")
Logger.logError(error)
Logger.log("Saved profile", category: .general, level: .info, privacy: .public)
```

Log content is **private by default** (redacted outside a debugger session). Pass `privacy: .public` only for static text and non-user values:

```swift
Logger.debug("[ProfileViewModel] Loaded \(items.count) items", privacy: .public)
Logger.debug("[ProfileViewModel] Loaded profile for \(email)")  // user data stays private
```

### Debug Flags

Add flags in `Services/UserDefaultKeys.swift`:

```swift
case enableNewFeature  // Add case

var flagDefault: Bool? {
    switch self {
    case .enableNewFeature: return false  // In-memory debug flag, resets on launch
    default: return nil
    }
}
```

A non-nil `flagDefault` makes the key an in-memory debug flag in debug builds: it starts at the default, changes are not saved, and release builds ignore it. Toggle it from a debug-only control (`#if DEBUG`) on the screen that uses it.

---

## 13. Testing Conventions

| Layer | Strategy |
|-------|----------|
| Services | Test the implementation with its own `UserDefaults` suite or a fake dependency |
| ViewModels | Pass fakes through the initializer; otherwise build `InjectableContainer.makePreview(defaults:)` and run inside `InjectableContainer.withContainer(_:perform:)` |
| Coordinator | Test that factory methods create the right ViewModel types |
| DI | Build a container per test; don't reset the shared one. Async tests that swap the container go in a `.serialized` suite |

Test targets: `Unit Tests/` (`BasicTemplateTests`, Swift Testing), `UI Tests/` (`BasicTemplateUITests`, XCTest). See `Unit Tests/BasicTests.swift` for examples.

---

## 14. Anti-Patterns (Never Do)

| Anti-Pattern | Why | Correct Approach |
|-------------|-----|------------------|
| Navigation in ViewModel | Breaks separation of concerns | Emit event → coordinator navigates |
| Navigation in View | Bypasses coordinator | Call ViewModel method |
| Business logic in View | Untestable, violates MVVM | Move to ViewModel or Service |
| Direct URLSession in ViewModel | Untestable, no logging | Put network calls in a service |
| Global mutable state outside AppModel | Unpredictable | AppModel or Service |
| Feature code in Core/ | Pollutes infrastructure | Feature folders |
| Loose files in ViewsAndViewModels/ | Breaks modular structure | One folder per screen |
| Skipping AppCoordinator registration | Screen won't appear | All 4 integration points |
| Forgetting `subscribeToViewModelEvents` | Events silently ignored | Always in factory method |
| Using `FactoryKit` / `@Injected` | Not in this project | Use `@InjectableProperty` |
| `print()` for production logging | No categories, no filtering | Use `Logger` |
| Storing ViewModel in AppModel | Lifecycle mismatch | Keep in ObservablePath stack |
| Pushing a child coordinator with `navigate(to:)` | A NavigationStack inside another one is not supported | `presentFullCover(to:)` or `presentSheet(to:)` |

---

## 15. Checklists

### New Screen Checklist

- [ ] Folder: `ViewsAndViewModels/{ScreenName}/`
- [ ] `{ScreenName}ViewModel.swift` — conforms to `ScreenViewModel`
- [ ] `{ScreenName}Screen.swift` — conforms to `ScreenView`
- [ ] ViewModel has: `screenId`, `eventSubject`, `cancellables`, `Event` enum
- [ ] View has: `typealias ViewModelType`, `@State viewModel`, `init(viewModel:)`
- [ ] `AppCoordinator.ScreenId` — case added
- [ ] `buildView` — case added with `.from(viewModel:)`
- [ ] `createViewModel(for:)` — case added
- [ ] Factory method — creates VM + `subscribeToViewModelEvents`
- [ ] All events handled in factory switch
- [ ] Dependencies injected via `@InjectableProperty`
- [ ] `#Preview` provided

### New Service Checklist

- [ ] Protocol defined (`{Name}Protocol`)
- [ ] Implementation in `Services/`
- [ ] Registered in `InjectableContainer+Ext.registerAll()`
- [ ] Injected where needed via `@InjectableProperty`
- [ ] Errors are typed and logged

### Code Review Checklist (AI Self-Check)

- [ ] Follows MVVM-C separation
- [ ] No navigation outside coordinator
- [ ] MARK sections present
- [ ] Correct naming conventions
- [ ] `@ObservationIgnored` on injected deps
- [ ] `[weak self]` in coordinator closures
- [ ] Uses `Logger` not `print`
- [ ] No secrets hardcoded
- [ ] Minimal diff — no unrelated changes

---

## Related Documents

| Document | When to Read |
|----------|-------------|
| [AI_INTEGRATION_GUIDE.md](./AI_INTEGRATION_GUIDE.md) | Always — entry point and task prompts |
| [COORDINATOR_GUIDE.md](./COORDINATOR_GUIDE.md) | Deep dive on coordinator pattern |
| [PROTOCOL_AND_INTEGRATION_GUIDE.md](./PROTOCOL_AND_INTEGRATION_GUIDE.md) | Protocol requirements quick lookup |
| [QUICK_REFERENCE.md](./QUICK_REFERENCE.md) | Copy-paste templates |
