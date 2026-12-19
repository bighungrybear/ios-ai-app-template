//
//  AI_INTEGRATION_GUIDE.md
//  iOS App Template (Basic)
//
//  Master entry point for AI-assisted iOS development in this project.
//

# AI Integration Guide — iOS App Template (Basic)

> **This is the mandatory entry point for all AI-assisted development on this project.**
> Before writing or modifying any code, read this guide and follow the documentation rules below.

---

## Mandatory Rules for AI

1. **Read the docs first.** Before creating or editing any file, consult the documentation set in `BasicTemplate/Doc/`. These documents are **rules**, not suggestions.
2. **Follow MVVM-C exactly.** Do not introduce alternative architectures (VIPER, TCA, plain MVVM without coordinator, etc.).
3. **Use `@InjectableProperty` for DI.** This project uses `InjectableContainer` — not FactoryKit, not `@Injected`, not manual singletons in ViewModels.
4. **Navigation lives in the coordinator only.** ViewModels emit events; Views never navigate directly.
5. **One folder per screen.** Every screen gets its own folder under `ViewsAndViewModels/`.
6. **Minimal diffs.** Only change files required by the task. Do not refactor unrelated code.
7. **Match existing style.** Follow naming, MARK sections, file headers, and patterns from existing files (see `HomeScreen`, `HomeViewModel`, `AppCoordinator`).

---

## Documentation Set (Read Order)

All files live in `BasicTemplate/Doc/`. Use them in this order:

| Priority | Document | Purpose | When to Read |
|----------|----------|---------|--------------|
| **1** | **AI_INTEGRATION_GUIDE.md** (this file) | Entry point, rules, task prompts | Always — start here |
| **2** | **AI_ARCHITECTURE_AND_STANDARDS.md** | Master architecture, design patterns, coding style, decision trees, anti-patterns | Before any new feature or structural change |
| **3** | **COORDINATOR_GUIDE.md** | Deep dive on MVVM-C coordinator pattern, navigation flow, AppModel, services | When adding screens or understanding navigation |
| **4** | **PROTOCOL_AND_INTEGRATION_GUIDE.md** | Protocol requirements + 4 AppCoordinator integration points | When wiring a new screen into AppCoordinator |
| **5** | **QUICK_REFERENCE.md** | Copy-paste templates for ViewModel, View, Service, navigation | During implementation for boilerplate |

### Task → Document Routing

| Task | Required Reading |
|------|-----------------|
| Create a new screen | This guide → AI_ARCHITECTURE_AND_STANDARDS → PROTOCOL_AND_INTEGRATION_GUIDE → QUICK_REFERENCE |
| Add navigation between screens | COORDINATOR_GUIDE → PROTOCOL_AND_INTEGRATION_GUIDE |
| Add a flow with its own start and end (onboarding, sign in) | COORDINATOR_GUIDE (Child Coordinators) → `Core/MVVM-C/ChildCoordinatorProtocol.swift` |
| Add a new service | AI_ARCHITECTURE_AND_STANDARDS (§6, §10) → QUICK_REFERENCE (Service Template) |
| Add networking, a database, sign-in or other larger features | AI_ARCHITECTURE_AND_STANDARDS (§9, §10): add a service in `Services/` behind a protocol |
| Add shared app data | AI_ARCHITECTURE_AND_STANDARDS (§3, §11) → `Models/AppDataStore.swift` |
| Add debug/feature flag | AI_ARCHITECTURE_AND_STANDARDS (§12) → `Services/UserDefaultKeys.swift` |
| Fix navigation bug | COORDINATOR_GUIDE → PROTOCOL_AND_INTEGRATION_GUIDE |
| Understand project layout | AI_ARCHITECTURE_AND_STANDARDS (§4) |
| Code review / self-check | AI_ARCHITECTURE_AND_STANDARDS (§14, §15) |

---

## Architecture at a Glance

```
MainApp → CoordinatorView → AppCoordinator → ViewModels → Views
                                    ↓
                              Services / AppModel
```

- **Pattern:** MVVM-C (Model · View · ViewModel · Coordinator)
- **DI:** `InjectableContainer` + `@InjectableProperty`
- **Observation:** `@Observable` macro
- **Navigation:** `NavigationStack` + `ObservablePath` + event-driven coordinator

For full details, see [AI_ARCHITECTURE_AND_STANDARDS.md](./AI_ARCHITECTURE_AND_STANDARDS.md).

---

## Quick Start Prompt Template

When asking AI to create a new screen, use this prompt:

```
Create a new screen called [ScreenName] for this iOS app (Basic template).

MANDATORY: Read and follow all docs in BasicTemplate/Doc/:
- AI_INTEGRATION_GUIDE.md (rules)
- AI_ARCHITECTURE_AND_STANDARDS.md (architecture & style)
- PROTOCOL_AND_INTEGRATION_GUIDE.md (protocol requirements)
- QUICK_REFERENCE.md (templates)

Requirements:
1. Create folder: ViewsAndViewModels/[ScreenName]/
2. Create ViewModel: [ScreenName]ViewModel.swift (conform to ScreenViewModel)
3. Create View: [ScreenName]Screen.swift (conform to ScreenView)
4. Update AppCoordinator.swift in 4 places:
   - Add case to ScreenId enum
   - Add case to buildView method
   - Add case to createViewModel method
   - Add factory method with subscribeToViewModelEvents

Use @InjectableProperty for dependencies (NOT FactoryKit).
Navigation via events only (NOT direct coordinator calls from ViewModel).
```

---

## Essential Information for AI

### 1. Folder Structure (REQUIRED)

**Each screen MUST have its own folder:**

```
ViewsAndViewModels/
└── [ScreenName]/                    # ← Create this folder first
    ├── [ScreenName]Screen.swift      # View file
    └── [ScreenName]ViewModel.swift   # ViewModel file
```

**Steps:**
1. Create folder: `ViewsAndViewModels/{ScreenName}/`
2. Create ViewModel file inside folder
3. Create View file inside same folder
4. Register in `AppCoordinator.swift` (4 places)

### 2. ViewModel Requirements

**File:** `ViewsAndViewModels/{ScreenName}/{ScreenName}ViewModel.swift`

```swift
import SwiftUI
import Combine

@Observable
final class {ScreenName}ViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    // MARK: - Event
    
    enum Event {
        case navigateToSomewhere
        case navigateBack
    }
    
    // MARK: - Properties
    
    let screenId: ScreenId
    var eventSubject = PassthroughSubject<Event, Never>()
    var cancellables = Set<AnyCancellable>()
    
    // Your custom properties
    var isLoading: Bool = false
    
    // MARK: - Dependencies
    
    @ObservationIgnored
    @InjectableProperty private var appModel: AppModel
    
    // MARK: - Init
    
    init(screenId: ScreenId) {
        self.screenId = screenId
    }
    
    // MARK: - Public API
    
    func doSomething() {
        eventSubject.send(.navigateToSomewhere)
    }
    
    func refresh() { }
}
```

### 3. View Requirements

**File:** `ViewsAndViewModels/{ScreenName}/{ScreenName}Screen.swift`

```swift
import SwiftUI

struct {ScreenName}Screen<ScreenId: ScreenIdentifiable>: ScreenView {
    typealias ViewModelType = {ScreenName}ViewModel<ScreenId>
    
    @State private var viewModel: {ScreenName}ViewModel<ScreenId>
    
    var body: some View {
        VStack {
            Text("Your Screen")
        }
        .onAppear {
            viewModel.refresh()
        }
    }
    
    init(viewModel: {ScreenName}ViewModel<ScreenId>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
}
```

### 4. AppCoordinator Integration (4 Places)

**File:** `Coordinator/AppCoordinator.swift`

#### Place 1: ScreenId Enum
```swift
enum ScreenId: String, ScreenIdentifiable {
    case {screenName}  // ← Add here (camelCase)
}
```

#### Place 2: buildView Method
```swift
func buildView(viewModel: (any ScreenViewModel)?) -> some View {
    switch viewModel?.screenId as? ScreenId {
    case .{screenName}:
        {ScreenName}Screen<ScreenId>.from(viewModel: viewModel)
    default:
        EmptyView()
    }
}
```

#### Place 3: createViewModel Method
```swift
func createViewModel(for destination: ScreenId) -> (any ScreenViewModel)? {
    switch destination {
    case .{screenName}:
        return create{ScreenName}ViewModel()
    }
}
```

#### Place 4: Factory Method
```swift
private func create{ScreenName}ViewModel() -> {ScreenName}ViewModel<ScreenId> {
    var viewModel = {ScreenName}ViewModel<ScreenId>(screenId: .{screenName})
    
    subscribeToViewModelEvents(&viewModel) { [weak self] event in
        switch event {
        case .navigateToSomewhere:
            self?.navigate(to: .someScreen)
        case .navigateBack:
            self?.navigateBack()
        }
    }
    
    return viewModel
}
```

---

## Key Protocols

### ScreenViewModel
- **Required:** `screenId: ScreenId`
- **Required:** `eventSubject: PassthroughSubject<EventType, Never>`
- **Required:** `cancellables: Set<AnyCancellable>`
- **Required:** `EventType` associated type (your Event enum)
- **Optional:** `refresh()` (default empty impl)

### ScreenView
- **Required:** `typealias ViewModelType = YourViewModel<ScreenId>`
- **Required:** `init(viewModel: ViewModelType)`
- **Required:** Store ViewModel as `@State`

### ScreenIdentifiable
- ScreenId enum must be String-backed
- Must conform to `Hashable` and `RawRepresentable`

---

## Dependency Injection

This project uses **`InjectableContainer`** — register in `AppRoot/InjectableContainer+Ext.swift`, consume via **`@InjectableProperty`**.

```swift
// Register (InjectableContainer+Ext.swift)
store(MyService() as MyServiceProtocol)

// Consume (ViewModel)
@ObservationIgnored
@InjectableProperty private var myService: MyServiceProtocol
```

**Do NOT use:** FactoryKit, `@Injected`, `@EnvironmentObject` for services, or direct `AppModel.shared` in ViewModels (inject instead).

---

## Navigation Methods

Available on coordinator (via `CoordinatorProtocol`):

| Method | Action |
|--------|--------|
| `navigate(to:)` | Push new screen |
| `navigateBack()` | Pop current screen |
| `navigateBack(to:)` | Pop to specific screen |
| `navigateToRoot()` | Clear entire stack |
| `presentSheet(to:)` | Present as sheet |
| `presentFullCover(to:)` | Present as full cover |
| `dismissSheet()` | Dismiss sheet |
| `dismissFullCover()` | Dismiss full cover |
| `push(_:)` | Push a view model the coordinator built with parameters |
| `presentSheet(_:)` / `presentFullCover(_:)` | Present a view model built with parameters |

A screen that needs a parameter (an id) gets a `ScreenId` case for its kind and a coordinator method that builds its view model with the parameter and calls `push(_:)`. For example `showDetail(id:)` creates `DetailViewModel(screenId: .detail, id: id)`, subscribes to its events and pushes it.

---

## Common AI Task Prompts

### Simple Screen
```
Create a [ScreenName] screen with basic UI. Follow all Doc/ guides.
Include: Event enum with .navigateBack, dismiss button, full AppCoordinator integration.
Use @InjectableProperty for dependencies.
```

### Screen with Navigation
```
Create a [ScreenName] screen that navigates to [OtherScreen] on [action].
Emit .navigateTo[OtherScreen] event. Handle .navigateBack in factory method.
Follow BasicTemplate/Doc/ rules.
```

### Screen with AppModel
```
Create a [ScreenName] screen accessing AppModel via @InjectableProperty.
Expose AppModel properties as computed properties on ViewModel.
Follow AI_ARCHITECTURE_AND_STANDARDS.md state management rules.
```

### Screen with Service
```
Create a [ScreenName] screen using [ServiceName] via @InjectableProperty.
Perform async operations with loading states. Use Logger for errors.
Register service in InjectableContainer+Ext if not already registered.
```

### New Service
```
Create [ServiceName] following AI_ARCHITECTURE_AND_STANDARDS.md §10.
Protocol + implementation in Services/. Register in InjectableContainer+Ext.
```

---

## AI Self-Check Checklist

Before finishing any task, verify:

- [ ] Read relevant Doc/ files for this task type
- [ ] Folder created: `ViewsAndViewModels/{ScreenName}/`
- [ ] ViewModel conforms to `ScreenViewModel` with all required properties
- [ ] View conforms to `ScreenView` with correct typealias and initializer
- [ ] AppCoordinator updated in all 4 places
- [ ] Factory method calls `subscribeToViewModelEvents`
- [ ] All events handled in factory switch
- [ ] Dependencies use `@InjectableProperty` (not FactoryKit)
- [ ] Injected deps marked `@ObservationIgnored`
- [ ] Navigation via events only (no direct coordinator calls from ViewModel)
- [ ] MARK sections follow project convention
- [ ] Uses `Logger` not `print`
- [ ] No unrelated files modified

---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| Protocol conformance error | Ensure `screenId`, `eventSubject`, `cancellables` all present |
| Navigation not working | Check `subscribeToViewModelEvents` in factory method |
| Events not received | Verify `eventSubject.send()` is called, not direct navigation |
| Type error in buildView | Use `MyScreen<ScreenId>.from(viewModel: viewModel)` |
| Screen not appearing | Verify all 4 AppCoordinator integration points |
| DI crash at runtime | Register dependency in `InjectableContainer+Ext.registerAll()` |
| View not updating | Check `@ObservationIgnored` is NOT on UI-driving properties |

---

## File Locations Reference

| What | Where |
|------|-------|
| Entry point | `AppRoot/MainApp.swift` |
| Coordinator | `Coordinator/AppCoordinator.swift` |
| DI registration | `AppRoot/InjectableContainer+Ext.swift` |
| DI infrastructure | `Core/Injection/` |
| MVVM-C protocols | `Core/MVVM-C/` |
| ViewModels | `ViewsAndViewModels/{ScreenName}/{ScreenName}ViewModel.swift` |
| Views | `ViewsAndViewModels/{ScreenName}/{ScreenName}Screen.swift` |
| Services | `Services/` |
| Shared data | `Models/AppDataStore.swift` (lifecycle: `Models/AppModel.swift`) |
| Logging | `Utils/Logger.swift` |
| Documentation | `Doc/` (this folder) |

---

## Summary

**AI must:**
1. Start with this guide and read the relevant Doc/ files for the task
2. Follow MVVM-C architecture without deviation
3. Use `@InjectableProperty` for all dependency injection
4. Create one folder per screen under `ViewsAndViewModels/`
5. Register every new screen in AppCoordinator (4 places)
6. Emit navigation events from ViewModels — never navigate directly
7. Match existing coding style and conventions
8. Self-check against the checklist before completing

**Documentation hierarchy:**
```
AI_INTEGRATION_GUIDE.md          ← You are here (rules + routing)
    └── AI_ARCHITECTURE_AND_STANDARDS.md  ← Architecture + style + patterns
        ├── COORDINATOR_GUIDE.md          ← Coordinator deep dive
        ├── PROTOCOL_AND_INTEGRATION_GUIDE.md  ← Protocol + wiring
        └── QUICK_REFERENCE.md            ← Templates
```
