//
//  COORDINATOR_GUIDE.md
//  iOS App Template (Basic)
//

# Coordinator Pattern Architecture Guide

This guide explains how the coordinator pattern works in this template and how to extend it for new features.

> **AI developers:** Start with [AI_INTEGRATION_GUIDE.md](./AI_INTEGRATION_GUIDE.md), then read [AI_ARCHITECTURE_AND_STANDARDS.md](./AI_ARCHITECTURE_AND_STANDARDS.md) before using this guide.

## Table of Contents
1. [How the Coordinator Works](#how-the-coordinator-works)
2. [File Naming Patterns & Structure](#file-naming-patterns--structure)
3. [Understanding the Protocols](#understanding-the-protocols)
4. [Hooking Up New Views and ViewModels](#hooking-up-new-views-and-viewmodels)
5. [Child Coordinators (Subcoordinators)](#child-coordinators-subcoordinators)
6. [Using AppModel and Adding Services](#using-appmodel-and-adding-services)

---

## How the Coordinator Works

### Architecture Overview

The coordinator pattern separates navigation logic from views and view models, making the app more maintainable and testable.

```
┌─────────────────────────────────────────────────────────┐
│                    App Entry Point                      │
│                     MainApp.swift                       │
│  └─> CoordinatorView (wraps NavigationStack)            │
└─────────────────────────────────────────────────────────┘
                        │
                        ▼
┌─────────────────────────────────────────────────────────┐
│                  AppCoordinator                         │
│  • Manages navigation state (ObservablePath)            │
│  • Creates ViewModels for each screen                   │
│  • Subscribes to ViewModel events                       │
│  • Handles navigation based on events                   │
└─────────────────────────────────────────────────────────┘
                        │
        ┌───────────────┼───────────────┐
        ▼               ▼               ▼
┌─────────────┐ ┌─────────────┐ ┌─────────────┐
│  ViewModel  │ │  ViewModel  │ │  ViewModel  │
│  (Screen 1) │ │  (Screen 2) │ │  (Screen 3) │
└─────────────┘ └─────────────┘ └─────────────┘
        │               │               │
        ▼               ▼               ▼
┌─────────────┐ ┌─────────────┐ ┌─────────────┐
│    View     │ │    View     │ │    View     │
│  (Screen 1) │ │  (Screen 2) │ │  (Screen 3) │
└─────────────┘ └─────────────┘ └─────────────┘
```

### Key Components

#### 1. **ObservablePath** (`ObservablePath.swift`)
- Manages the navigation stack state
- Tracks `pathIdStack` (String array) and `viewModelStack` (ViewModel array)
- Automatically syncs both arrays when navigation occurs
- Supports sheets and full-screen covers

#### 2. **CoordinatorProtocol** (`CoordinatorProtocol.swift`)
- Defines the interface all coordinators must implement
- Provides default implementations for navigation methods
- Handles ViewModel creation and event subscriptions

#### 3. **AppCoordinator** (`AppCoordinator.swift`)
- Concrete implementation of `CoordinatorProtocol`
- Defines `ScreenId` enum for all navigation destinations
- Creates ViewModels and subscribes to their events
- Maps events to navigation actions

#### 4. **ScreenViewModel Protocol** (`ScreenViewModel.swift`)
- Base protocol for all ViewModels
- Requires:
  - `screenId`: Identifies the screen
  - `EventType`: Enum of events this ViewModel can emit
  - `eventSubject`: PassthroughSubject for emitting events
  - `eventPublisher`: Public publisher for coordinator subscription

#### 5. **ScreenView Protocol** (`ScreenView.swift`)
- Base protocol for all Views
- Provides `from(viewModel:)` static method for type-safe view creation

### Navigation Flow

1. **User Action** → View calls ViewModel method
2. **ViewModel** → Emits event via `eventSubject.send(.someEvent)`
3. **Coordinator** → Receives event (subscribed via `subscribeToViewModelEvents`)
4. **Coordinator** → Performs navigation (e.g., `navigate(to: .someScreen)`)
5. **ObservablePath** → Updates navigation stack
6. **SwiftUI** → Reacts to path changes and shows new screen

### Example Flow

```swift
// 1. User taps button in View
Button("Go to Settings") {
    viewModel.navigateToSettings()
}

// 2. ViewModel emits event
func navigateToSettings() {
    eventSubject.send(.navigateToSettings)
}

// 3. Coordinator receives event (subscribed in createViewModel)
subscribeToViewModelEvents(&viewModel) { [weak self] event in
    switch event {
    case .navigateToSettings:
        self?.navigate(to: .settings)
    }
}

// 4. Navigation happens
func navigate(to: .settings) {
    let viewModel = createViewModel(for: .settings)
    observablePath.append(viewModel)
}
```

---

## File Naming Patterns & Structure

### Directory Structure

**IMPORTANT**: Each screen must have its own folder in `ViewsAndViewModels/`. The folder name should match the screen name (e.g., `MyNewScreen/`), and it should contain both the View and ViewModel files.

```
BasicTemplate/
├── AppRoot/                    # App entry point
│   ├── AppDelegate.swift
│   ├── InjectableContainer+Ext.swift      # Dependency injection registration
│   ├── InjectableContainer+Preview.swift  # Container for previews and tests
│   └── MainApp.swift
│
├── Coordinator/                # Navigation coordination
│   ├── AppCoordinator.swift    # Main coordinator
│   ├── CoordinatorView.swift   # Root view wrapper
│   ├── CoordinatorEnvironment.swift
│   └── ChildCoordinatorScreen.swift  # Shows a child coordinator's flow
│
├── Core/                       # Core protocols & infrastructure
│   ├── MVVM-C/
│   │   ├── ChildCoordinatorProtocol.swift
│   │   ├── CoordinatorProtocol.swift
│   │   ├── ObservablePath.swift
│   │   ├── ScreenIdViewModel.swift
│   │   ├── ScreenView.swift
│   │   └── ScreenViewModel.swift
│   ├── Injection/
│   │   ├── InjectableContainer.swift
│   │   └── InjectableProperty.swift
│   ├── Errors/AppError.swift
│   └── State/LoadState.swift
│
├── Models/
│   ├── AppModel.swift          # App lifecycle events
│   └── AppDataStore.swift      # In-memory data shared between screens
│
├── Services/                   # Business logic services
│   ├── UserDefaultsService.swift
│   └── UserDefaultKeys.swift
│
└── ViewsAndViewModels/         # Screen implementations
    │                           # ⚠️ Each screen gets its own folder
    ├── Home/                   # ← The starting screen
    │   ├── HomeScreen.swift
    │   └── HomeViewModel.swift
    ├── MyNewScreen/            # ← Create folder for your new screen
    │   ├── MyNewScreen.swift   #    View file
    │   └── MyNewViewModel.swift #   ViewModel file
    └── ...
```

**Folder Naming Convention**: 
- Folder name: `{ScreenName}Screen/` (e.g., `MyNewScreen/`, `ProfileScreen/`)
- View file: `{ScreenName}Screen.swift`
- ViewModel file: `{ScreenName}ViewModel.swift`

### Naming Conventions

#### ViewModels
- **Pattern**: `{ScreenName}ViewModel.swift`
- **Class name**: `{ScreenName}ViewModel<ScreenId>`
- **Example**: `HomeViewModel<ScreenId>`

#### Views
- **Pattern**: `{ScreenName}Screen.swift`
- **Struct name**: `{ScreenName}Screen<ScreenId>`
- **Example**: `HomeScreen<ScreenId>`

#### Screen IDs
- **Location**: Defined in `AppCoordinator.ScreenId` enum
- **Pattern**: `camelCase`
- **Example**: `.home`, `.profile`, `.settings`

#### Events
- **Location**: Inside ViewModel as nested enum
- **Pattern**: `Event` enum with `camelCase` cases
- **Example**: 
  ```swift
  enum Event: ScreenEvent {
      case navigateToSettings
      case save
      case dismissed
  }
  ```

---

## Understanding the Protocols

Before hooking up new screens, it's important to understand the protocols involved:

### Protocol Requirements

#### 1. **ScreenIdentifiable Protocol**
- **Location**: `Core/MVVM-C/ScreenViewModel.swift`
- **Purpose**: Ensures screen IDs are String-backed enums
- **Requirements**: Must conform to `Hashable` and `RawRepresentable` where `RawValue == String`
- **Usage**: Your `ScreenId` enum in `AppCoordinator` must conform to this

```swift
// In AppCoordinator.swift
enum ScreenId: String, ScreenIdentifiable {  // ← Must conform to ScreenIdentifiable
    case home
    case myNewScreen
}
```

#### 2. **ScreenEvent Protocol**
- **Location**: `Core/MVVM-C/ScreenViewModel.swift`
- **Purpose**: Marker protocol for all ViewModel events
- **Requirements**: Empty protocol (just a marker)
- **Usage**: Your ViewModel's `Event` enum must conform to this

```swift
// In your ViewModel
enum Event: ScreenEvent {  // ← Must conform to ScreenEvent
    case navigateToSomewhere
    case dismissed
}
```

#### 3. **ScreenViewModel Protocol**
- **Location**: `Core/MVVM-C/ScreenViewModel.swift`
- **Purpose**: Defines the interface all ViewModels must implement
- **Required Properties**:
  - `associatedtype EventType: ScreenEvent` - Your Event enum
  - `associatedtype ScreenIdType: ScreenIdentifiable` - Your ScreenId enum (inferred from `screenId`, you never write it)
  - `var screenId: ScreenIdType { get }` - The current screen ID
  - `var eventSubject: PassthroughSubject<EventType, Never> { get }` - For emitting events
  - `var eventPublisher: AnyPublisher<EventType, Never> { get }` - Public publisher (has default impl)
  - `var cancellables: Set<AnyCancellable> { get set }` - For Combine subscriptions
  - `func refresh()` - Optional refresh method (has default empty impl)

**Example Implementation**:
```swift
@Observable
final class MyViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    // Required: Event type
    enum Event: ScreenEvent {
        case navigateToSomewhere
    }
    
    // Required: Screen ID
    let screenId: ScreenId
    
    // Required: Event subject
    var eventSubject = PassthroughSubject<Event, Never>()
    
    // Required: Cancellables
    var cancellables = Set<AnyCancellable>()
    
    // Optional: refresh() has default empty implementation
}
```

#### 4. **ScreenView Protocol**
- **Location**: `Core/MVVM-C/ScreenView.swift`
- **Purpose**: Enables type-safe view creation from protocol-typed ViewModels
- **Required Properties**:
  - `associatedtype ViewModelType: ScreenViewModel` - Your specific ViewModel type
  - `init(viewModel: ViewModelType)` - Initializer taking your ViewModel
- **Provides**: `static func from(viewModel: (any ScreenViewModel)?)` - Type-safe factory method

**Example Implementation**:
```swift
struct MyScreen<ScreenId: ScreenIdentifiable>: ScreenView {
    // Required: Specify your ViewModel type
    typealias ViewModelType = MyViewModel<ScreenId>
    
    // Required: Store ViewModel as @State
    @State private var viewModel: MyViewModel<ScreenId>
    
    // Required: Initializer
    init(viewModel: MyViewModel<ScreenId>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
    
    var body: some View {
        // Your UI
    }
}
```

### Why These Protocols?

1. **Type Safety**: Protocols ensure compile-time checking
2. **Consistency**: All screens follow the same pattern
3. **Flexibility**: Coordinator can work with any screen without knowing concrete types
4. **Testability**: Easy to mock ViewModels for testing

---

## Hooking Up New Views and ViewModels

### Complete Integration Guide

You need to modify `AppCoordinator.swift` in **4 specific places**. Here's exactly where and how:

#### Step 1: Add Screen ID to Enum

**Location**: `AppCoordinator.swift`, inside the `AppCoordinator` class

**Find this code**:
```swift
enum ScreenId: String, ScreenIdentifiable {
    case home
    // ... existing cases
}
```

**Add your case**:
```swift
enum ScreenId: String, ScreenIdentifiable {
    case home
    case myNewScreen  // ← ADD THIS LINE
    // ... existing cases
}
```

**Why**: The `ScreenId` enum must conform to `ScreenIdentifiable` protocol, which requires it to be a String-backed enum. This is used throughout the coordinator for type-safe navigation.

#### Step 2: Create ViewModel (Must Conform to ScreenViewModel Protocol)

**IMPORTANT: Each screen must have its own folder in ViewsAndViewModels/**

**Location**: 
1. First, create a folder: `ViewsAndViewModels/MyNewScreen/`
2. Then create the file: `ViewsAndViewModels/MyNewScreen/MyNewViewModel.swift`

**Folder Structure**: Each screen gets its own folder containing both the View and ViewModel files:
```
ViewsAndViewModels/
└── MyNewScreen/
    ├── MyNewScreen.swift          # View file
    └── MyNewViewModel.swift       # ViewModel file
```

**Protocol Requirements**: Your ViewModel MUST conform to `ScreenViewModel` protocol. Here's what's required:

```swift
import SwiftUI
import Combine

@Observable
final class MyNewViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    // MARK: Type
    
    // REQUIRED: Event enum must conform to ScreenEvent protocol
    enum Event: ScreenEvent {
        case navigateToSomewhere
        case dismissed
        // Add your events here
    }
    
    // MARK: Properties
    
    // REQUIRED: Screen ID (from ScreenViewModel protocol)
    let screenId: ScreenId
    
    // REQUIRED: Event subject (from ScreenViewModel protocol)
    var eventSubject = PassthroughSubject<Event, Never>()
    
    // REQUIRED: Cancellables (from ScreenViewModel protocol)
    var cancellables = Set<AnyCancellable>()
    
    // Your custom ViewModel properties
    var someProperty: String = ""
    var isLoading: Bool = false
    
    // MARK: Dependencies
    
    @ObservationIgnored
    @InjectableProperty private var appModel: AppModel
    
    // MARK: Initialization
    
    // REQUIRED: Must take screenId parameter
    init(screenId: ScreenId) {
        self.screenId = screenId
    }
    
    // MARK: Methods
    
    func doSomething() {
        // Your logic here
        // Emit event using eventSubject (required by protocol)
        eventSubject.send(.navigateToSomewhere)
    }
    
    // OPTIONAL: refresh() has default empty implementation in protocol
    func refresh() {
        // Refresh logic if needed
    }
}
```

**Key Protocol Requirements**:
- ✅ Must conform to `ScreenViewModel`
- ✅ Must have `Event` enum conforming to `ScreenEvent`
- ✅ Must have `screenId: ScreenId` property
- ✅ Must have `eventSubject: PassthroughSubject<Event, Never>`
- ✅ Must have `cancellables: Set<AnyCancellable>`
- ✅ Must be generic over `ScreenId: ScreenIdentifiable`

#### Step 3: Create View (Must Conform to ScreenView Protocol)

**Location**: Create new file in the same folder: `ViewsAndViewModels/MyNewScreen/MyNewScreen.swift`

**Note**: The View file goes in the same folder as the ViewModel (created in Step 2).

**Protocol Requirements**: Your View MUST conform to `ScreenView` protocol:

```swift
import SwiftUI

// REQUIRED: Must conform to ScreenView protocol
struct MyNewScreen<ScreenId: ScreenIdentifiable>: ScreenView {
    // REQUIRED: Must specify ViewModelType (from ScreenView protocol)
    typealias ViewModelType = MyNewViewModel<ScreenId>
    
    // REQUIRED: Store ViewModel as @State
    @State private var viewModel: MyNewViewModel<ScreenId>
    
    var body: some View {
        VStack {
            Text("My New Screen")
            
            Button("Do Something") {
                viewModel.doSomething()
            }
        }
        .onAppear {
            viewModel.refresh()
        }
    }
    
    // REQUIRED: Must have this initializer (from ScreenView protocol)
    init(viewModel: MyNewViewModel<ScreenId>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
}
```

**Key Protocol Requirements**:
- ✅ Must conform to `ScreenView`
- ✅ Must specify `typealias ViewModelType = YourViewModel<ScreenId>`
- ✅ Must have `init(viewModel: ViewModelType)` initializer
- ✅ Must store ViewModel as `@State`

#### Step 4: Register View in buildView Method

**Location**: `AppCoordinator.swift`, inside the `buildView(viewModel:)` method 

**Find this code**:
```swift
@ViewBuilder
func buildView(viewModel: (any ScreenViewModel)?) -> some View {
    switch viewModel?.screenId as? ScreenId {
    case .home:
        HomeScreen<ScreenId>.from(viewModel: viewModel)
    // ... other cases
    default:
        EmptyView()
    }
}
```

**Add your case**:
```swift
@ViewBuilder
func buildView(viewModel: (any ScreenViewModel)?) -> some View {
    switch viewModel?.screenId as? ScreenId {
    case .home:
        HomeScreen<ScreenId>.from(viewModel: viewModel)
    case .myNewScreen:  // ← ADD THIS CASE
        MyNewScreen<ScreenId>.from(viewModel: viewModel)
    // ... other cases
    default:
        EmptyView()
    }
}
```

**Why**: The `buildView` method uses the `ScreenView.from(viewModel:)` static method (provided by the `ScreenView` protocol) to create your view from a protocol-typed ViewModel. This enables type-safe view creation.

#### Step 5: Register ViewModel Creation in createViewModel Method

**Location**: `AppCoordinator.swift`, inside the `createViewModel(for:)` method 

**Find this code**:
```swift
func createViewModel(for destination: ScreenId) -> (any ScreenViewModel)? {
    switch destination {
    case .home:
        return createHomeViewModel()
    // ... other cases
    }
}
```

**Add your case**:
```swift
func createViewModel(for destination: ScreenId) -> (any ScreenViewModel)? {
    switch destination {
    case .home:
        return createHomeViewModel()
    case .myNewScreen:  // ← ADD THIS CASE
        return createMyNewViewModel()
    // ... other cases
    }
}
```

**Why**: This method is called by the coordinator when navigating to a screen. It creates the appropriate ViewModel based on the `ScreenId`.

#### Step 6: Implement ViewModel Factory Method

**Location**: `AppCoordinator.swift`, in the `ViewModel Factory` extension section 

**Add this new method** (typically after other factory methods):
```swift
private func createMyNewViewModel() -> MyNewViewModel<ScreenId> {
    // Create ViewModel instance
    var viewModel = MyNewViewModel<ScreenId>(screenId: .myNewScreen)
    
    // REQUIRED: Subscribe to ViewModel events using subscribeToViewModelEvents
    // This is how the coordinator receives navigation requests from the ViewModel
    subscribeToViewModelEvents(&viewModel) { [weak self] event in
        switch event {
        case .navigateToSomewhere:
            // Handle navigation event
            self?.navigate(to: .someOtherScreen)
        case .dismissed:
            // Handle dismiss event
            self?.navigateBack()
        }
    }
    
    return viewModel
}
```

**Why**: 
- The factory method creates your ViewModel instance
- `subscribeToViewModelEvents` (from `CoordinatorProtocol`) subscribes to the ViewModel's `eventPublisher`
- When the ViewModel emits events via `eventSubject.send()`, the coordinator receives them and performs navigation
- The `[weak self]` capture prevents retain cycles

### Visual Integration Map

Here's where each piece goes in `AppCoordinator.swift`:

```
AppCoordinator.swift
│
├── enum ScreenId: String, ScreenIdentifiable {  ← Step 1: Add case here
│       case myNewScreen
│   }
│
├── func buildView(viewModel:) -> some View {  ← Step 4: Add case here
│       case .myNewScreen:
│           MyNewScreen<ScreenId>.from(viewModel: viewModel)
│   }
│
├── func createViewModel(for:) -> ScreenViewModel? {  ← Step 5: Add case here
│       case .myNewScreen:
│           return createMyNewViewModel()
│   }
│
└── private func createMyNewViewModel() {  ← Step 6: Add method here
        var viewModel = MyNewViewModel<ScreenId>(screenId: .myNewScreen)
        subscribeToViewModelEvents(&viewModel) { ... }
        return viewModel
    }
```

### Complete Example: Adding a "Profile" Screen

Here's a complete example showing all pieces working together:

#### 1. ScreenId Enum (AppCoordinator.swift)
```swift
enum ScreenId: String, ScreenIdentifiable {
    case home
    case profile  // ← Added
}
```

#### 2. ViewModel (ViewsAndViewModels/ProfileScreen/ProfileViewModel.swift)
```swift
@Observable
final class ProfileViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    enum Event: ScreenEvent {
        case navigateToSettings
        case dismissed
    }
    
    let screenId: ScreenId
    var eventSubject = PassthroughSubject<Event, Never>()
    var cancellables = Set<AnyCancellable>()
    
    @ObservationIgnored
    @InjectableProperty private var userDefaults: UserDefaultsServiceProtocol
    
    var userName: String? {
        userDefaults.object(forKey: .userName) as? String  // add `case userName` to UserDefaultKeys
    }
    
    init(screenId: ScreenId) {
        self.screenId = screenId
    }
    
    func goToSettings() {
        eventSubject.send(.navigateToSettings)
    }
    
    func dismiss() {
        eventSubject.send(.dismissed)
    }
}
```

#### 3. View (ViewsAndViewModels/ProfileScreen/ProfileScreen.swift)
```swift
struct ProfileScreen<ScreenId: ScreenIdentifiable>: ScreenView {
    typealias ViewModelType = ProfileViewModel<ScreenId>
    
    @State private var viewModel: ProfileViewModel<ScreenId>
    
    var body: some View {
        VStack {
            Text("Profile")
            if let name = viewModel.userName {
                Text(name)
            }
            Button("Settings") {
                viewModel.goToSettings()
            }
        }
    }
    
    init(viewModel: ProfileViewModel<ScreenId>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
}
```

#### 4. AppCoordinator Integration (AppCoordinator.swift)

**In buildView method:**
```swift
case .profile:
    ProfileScreen<ScreenId>.from(viewModel: viewModel)
```

**In createViewModel method:**
```swift
case .profile:
    return createProfileViewModel()
```

**Factory method:**
```swift
private func createProfileViewModel() -> ProfileViewModel<ScreenId> {
    var viewModel = ProfileViewModel<ScreenId>(screenId: .profile)
    
    subscribeToViewModelEvents(&viewModel) { [weak self] event in
        switch event {
        case .navigateToSettings:
            self?.navigate(to: .settings)
        case .dismissed:
            self?.navigateBack()
        }
    }
    
    return viewModel
}
```

### Navigation Methods

The coordinator provides several navigation methods (from `CoordinatorProtocol`):

```swift
// Navigate forward (pushes new screen)
coordinator.navigate(to: .myNewScreen)

// Navigate back (pops current screen)
coordinator.navigateBack()

// Navigate back to specific screen
coordinator.navigateBack(to: .home)

// Navigate to root (clears entire stack)
coordinator.navigateToRoot()

// Present as sheet
coordinator.presentSheet(to: .myNewScreen)

// Present as full screen cover
coordinator.presentFullCover(to: .myNewScreen)

// Dismiss sheet/full cover
coordinator.dismissSheet()
coordinator.dismissFullCover()
```

### Protocol Method Reference

#### ScreenViewModel Protocol Methods

| Method/Property | Required? | Purpose | Default Implementation |
|----------------|-----------|---------|------------------------|
| `screenId: ScreenId` | ✅ Required | Identifies the screen | None |
| `eventSubject: PassthroughSubject<EventType, Never>` | ✅ Required | Emits events to coordinator | None |
| `eventPublisher: AnyPublisher<EventType, Never>` | ✅ Required | Public publisher for coordinator | ✅ Yes (erases eventSubject) |
| `cancellables: Set<AnyCancellable>` | ✅ Required | Stores Combine subscriptions | None |
| `refresh()` | ⚠️ Optional | Called when screen appears | ✅ Yes (empty) |

#### ScreenView Protocol Methods

| Method/Property | Required? | Purpose | Default Implementation |
|----------------|-----------|---------|------------------------|
| `typealias ViewModelType` | ✅ Required | Specifies ViewModel type | None |
| `init(viewModel: ViewModelType)` | ✅ Required | Initializes view with ViewModel | None |
| `static func from(viewModel:)` | ✅ Provided | Factory method for type-safe creation | ✅ Yes (in protocol extension) |

### Common Mistakes to Avoid

1. **Forgetting to conform to protocols**
   ```swift
   // ❌ Wrong
   final class MyViewModel: ScreenViewModel { ... }
   
   // ✅ Correct
   final class MyViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel { ... }
   ```

2. **Missing required properties**
   ```swift
   // ❌ Wrong - missing eventSubject
   final class MyViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
       let screenId: ScreenId
       // Missing eventSubject!
   }
   ```

3. **Not subscribing to events in factory method**
   ```swift
   // ❌ Wrong - events won't be handled
   private func createMyViewModel() -> MyViewModel<ScreenId> {
       return MyViewModel<ScreenId>(screenId: .myScreen)
       // Missing subscribeToViewModelEvents!
   }
   ```

4. **Wrong typealias in View**
   ```swift
   // ❌ Wrong
   typealias ViewModelType = SomeOtherViewModel<ScreenId>
   
   // ✅ Correct
   typealias ViewModelType = MyViewModel<ScreenId>
   ```

5. **Not using .from() method in buildView**
   ```swift
   // ❌ Wrong
   case .myScreen:
       MyScreen(viewModel: viewModel)  // Won't compile - type mismatch
   
   // ✅ Correct
   case .myScreen:
       MyScreen<ScreenId>.from(viewModel: viewModel)
   ```

### Accessing Coordinator from View

If you need to access the coordinator from a view:

```swift
struct MyNewScreen<ScreenId: ScreenIdentifiable>: ScreenView {
    @Environment(\.coordinator) private var coordinator
    
    var body: some View {
        // Use coordinator if needed
    }
}
```

---

## Child Coordinators (Subcoordinators)

A child coordinator runs a flow for a parent coordinator. A flow is a group of screens with a start and an end, such as onboarding, sign in or checkout. The flow's screens, routes and event handling stay out of `AppCoordinator`, and the parent only hears how the flow ended.

### How It Works

A child coordinator is built like `AppCoordinator`. To its parent, the whole flow is one screen, and the child coordinator is that screen's ViewModel:

```
AppCoordinator (parent)
│  presentFullCover(to: .onboarding)
▼
OnboardingCoordinator (child)      ← the flow's ViewModel in the parent, and a coordinator
│                                    with its own ScreenId and NavigationStack
▼
ChildCoordinatorScreen             ← the flow's View in the parent
│  shows CoordinatorView(coordinator: child)
▼
   welcome → permissions → eventSubject.send(.finished)
                                   │
AppCoordinator  ◄──────────────────┘  receives .finished, calls dismissFullCover()
```

| Piece | File | What it does |
|-------|------|--------------|
| `ChildCoordinatorProtocol` | `Core/MVVM-C/ChildCoordinatorProtocol.swift` | `CoordinatorProtocol` and `ScreenViewModel` together: a coordinator for the flow's screens that is also the flow's ViewModel in the parent |
| `ChildCoordinatorScreen` | `Coordinator/ChildCoordinatorScreen.swift` | The parent's View for the flow: a `CoordinatorView` for the child |

Everything else is reused. The child gets `navigate(to:)`, `navigateBack()`, sheets and full screen covers from `CoordinatorProtocol`, and keeps its stack in its own `ObservablePath`. The parent registers the flow in the same 4 places as a screen and receives its events with `subscribeToViewModelEvents`.

A child coordinator has two screen ID types, so their names matter:

- `ScreenId` is its own enum: the screens inside the flow, as in `AppCoordinator`.
- `ParentScreenId` is its generic parameter: the parent's screen IDs. The child's `screenId` property is the flow's case in that enum. It is generic the way a ViewModel is generic over `ScreenId`, so the child does not know which coordinator presents it.

### Complete Example: An Onboarding Flow

Two screens, Welcome then Permissions, started from Home.

#### 1. The Screens (ViewsAndViewModels/Welcome/, ViewsAndViewModels/Permissions/)

Build them like any other screen (see [Hooking Up New Views and ViewModels](#hooking-up-new-views-and-viewmodels)). Screens are generic over `ScreenId`, so the same screen works in the parent or in a child. The last screen's event is the one that ends the flow:

```swift
@Observable
final class PermissionsViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    
    /// What this screen asks its coordinator to do
    enum Event {
        case finished
    }
    
    // MARK: - Properties
    
    let screenId: ScreenId
    
    var eventSubject = PassthroughSubject<Event, Never>()
    var cancellables = Set<AnyCancellable>()
    
    // MARK: - Init
    
    init(screenId: ScreenId) {
        self.screenId = screenId
    }
    
    // MARK: - Public API
    
    func finish() {
        eventSubject.send(.finished)
    }
}
```

`WelcomeViewModel` is the same with `case navigateToPermissions`. Each View is a `ScreenView` with a button that calls its ViewModel and a `.navigationTitle`.

#### 2. The Child Coordinator (Coordinator/OnboardingCoordinator.swift)

```swift
/// Child coordinator for the onboarding flow: Welcome, then Permissions.
/// AppCoordinator presents it as a full screen cover and dismisses it when it sends `.finished`.
final class OnboardingCoordinator<ParentScreenId: ScreenIdentifiable>: ChildCoordinatorProtocol {
    
    // MARK: Type
    
    /// Navigation destinations in the onboarding flow
    enum ScreenId: String, ScreenIdentifiable {
        /// The first screen of the flow
        case welcome
        case permissions
        
        /// Get ScreenPath from a String identifier
        static func from(idString: String) -> ScreenId? {
            ScreenId(rawValue: idString)
        }
    }
    
    /// What the flow tells its parent
    enum Event {
        /// The user reached the end of the flow
        case finished
    }
    
    // MARK: Properties
    
    /// The flow's case in the parent's ScreenId enum - REQUIRED by ScreenViewModel protocol
    let screenId: ParentScreenId
    
    /// Observable navigation path wrapper for SwiftUI binding
    let observablePath = ObservablePath<ScreenId>()
    
    /// Sends events to the parent coordinator
    let eventSubject = PassthroughSubject<Event, Never>()
    
    /// Cancellables storage
    var cancellables = Set<AnyCancellable>()
    
    /// The screen at the bottom of the flow's stack
    let root: ScreenId
    
    // MARK: Lifecycle
    
    /// - Parameters:
    ///   - screenId: The flow's case in the parent's ScreenId enum.
    ///   - root: The first screen.
    init(screenId: ParentScreenId, root: ScreenId = .welcome) {
        self.screenId = screenId
        self.root = root
        // Creates the first screen when the flow starts
        observablePath.rootViewModelCreate = { [weak self] in
            return self?.createViewModel(for: root)
        }
    }
    
    // MARK: Methods
    
    /// Builds the view for a view model.
    @ViewBuilder
    func buildView(viewModel: (any ScreenViewModel)?) -> some View {
        switch viewModel?.screenId as? ScreenId {
        case .welcome:
            WelcomeScreen<ScreenId>.from(viewModel: viewModel)
        case .permissions:
            PermissionsScreen<ScreenId>.from(viewModel: viewModel)
        default:
            EmptyView()
        }
    }
}

// MARK: ViewModel Factory
extension OnboardingCoordinator {
    
    /// Creates the ViewModel for a ScreenId destination
    ///
    /// Required by CoordinatorProtocol
    func createViewModel(for destination: ScreenId) -> (any ScreenViewModel)? {
        switch destination {
        case .welcome:
            return createWelcomeViewModel()
        case .permissions:
            return createPermissionsViewModel()
        }
    }
    
    // MARK: - ViewModel Factory Methods
    
    private func createWelcomeViewModel() -> WelcomeViewModel<ScreenId> {
        var viewModel = WelcomeViewModel<ScreenId>(screenId: .welcome)
        
        subscribeToViewModelEvents(&viewModel) { [weak self] event in
            switch event {
            case .navigateToPermissions:
                self?.navigate(to: .permissions)
            }
        }
        
        return viewModel
    }
    
    private func createPermissionsViewModel() -> PermissionsViewModel<ScreenId> {
        var viewModel = PermissionsViewModel<ScreenId>(screenId: .permissions)
        
        subscribeToViewModelEvents(&viewModel) { [weak self] event in
            switch event {
            case .finished:
                // Tell the parent the flow is over. The parent dismisses it
                self?.eventSubject.send(.finished)
            }
        }
        
        return viewModel
    }
}
```

#### 3. Parent Integration (AppCoordinator.swift)

The same 4 places as a screen.

**In ScreenId enum:**
```swift
/// The onboarding flow, run by OnboardingCoordinator
case onboarding
```

**In buildView method:**
```swift
case .onboarding:
    ChildCoordinatorScreen<OnboardingCoordinator<ScreenId>>.from(viewModel: viewModel)
```

**In createViewModel method:**
```swift
case .onboarding:
    return createOnboardingViewModel()
```

**Factory method** (the child coordinator is the ViewModel, so this is the same as for a screen):
```swift
private func createOnboardingViewModel() -> OnboardingCoordinator<ScreenId> {
    var viewModel = OnboardingCoordinator<ScreenId>(screenId: .onboarding)
    
    subscribeToViewModelEvents(&viewModel) { [weak self] event in
        switch event {
        case .finished:
            // Use dismissSheet() if you present the flow as a sheet
            self?.dismissFullCover()
        }
    }
    
    return viewModel
}
```

#### 4. Start the Flow

Present it like a screen, for example from Home's factory method when `HomeViewModel` sends `case navigateToOnboarding`:

```swift
subscribeToViewModelEvents(&viewModel) { [weak self] event in
    switch event {
    case .navigateToOnboarding:
        self?.presentFullCover(to: .onboarding)
    }
}
```

### Rules and Tips

- **Present, never push.** Use `presentFullCover(to:)` or `presentSheet(to:)`. `navigate(to: .onboarding)` would put a `NavigationStack` inside another one, which SwiftUI does not support.
- **Dismiss the way you presented.** A flow presented with `presentSheet(to:)` must be closed with `dismissSheet()` in the parent's factory method, not `dismissFullCover()`.
- **A sheet can be swiped away** without the child sending an event. The flow is released, but the parent is not told. Use a full screen cover, or `.interactiveDismissDisabled()` on the flow's screens, when the parent must know how the flow ended.
- **Pass data in through the child's `init`** and **send results back in the event**, for example `case finished(allowsNotifications: Bool)`.
- **Each run starts fresh.** Presenting the flow calls the factory method, which creates a new child coordinator.
- **Inside the flow, `@Environment(\.coordinator)` is the child**, because `CoordinatorView` sets it.
- **Flows can nest.** A child coordinator can present a child coordinator of its own the same way.
- **Screens pushed on the parent's stack** are not a child coordinator: add them to the parent's `ScreenId`. To keep `AppCoordinator.swift` short, move a feature's factory methods into an `extension AppCoordinator` in its own file, such as `Coordinator/AppCoordinator+Checkout.swift` (without `private`, so `createViewModel` can call them).

---

## Using AppModel and Adding Services

### AppModel and AppDataStore

- **`AppModel`** (`Models/AppModel.swift`) carries app lifecycle state: `isActive` and the typed `lifecyclePublisher`.
- **`AppDataStore`** (`Models/AppDataStore.swift`) holds data that several screens read and change while the app runs. It is `@Observable` and in memory only; save what must survive a relaunch with `UserDefaultsService` or a service of your own.

### Using AppDataStore in ViewModels

#### 1. Inject it

```swift
@Observable
final class MyViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    @ObservationIgnored
    @InjectableProperty private var store: AppDataStore
    
    // Expose properties for SwiftUI observation
    var counter: Int { store.counter }
    
    func increment() { store.counter += 1 }
}
```

`counter` is an illustration: add the properties your app needs to `AppDataStore`.

#### 2. Observe changes

Since `AppDataStore` is `@Observable`, views that read `viewModel.counter` update when any screen changes it:

```swift
var body: some View {
    Text("\(viewModel.counter)")
}
```

#### 3. React to App Lifecycle

`MainApp` maps `scenePhase` changes to typed `AppLifecycleEvent` values on `AppModel`.
Subscribe to `lifecyclePublisher` instead of posting or observing `NotificationCenter` names:

```swift
appModel.lifecyclePublisher
    .filter { $0 == .didBecomeActive }
    .sink { [weak self] _ in
        self?.refresh()
    }
    .store(in: &cancellables)
```

`appModel.isActive` holds the current state for SwiftUI observation.

### Adding New Services

#### Step 1: Create Service

Create `Services/MyService.swift`:

```swift
import Foundation

/// Protocol for dependency injection
protocol MyServiceProtocol {
    func doSomething() async throws -> String
}

/// Concrete implementation
final class MyService: MyServiceProtocol {
    @InjectableProperty private var userDefaults: UserDefaultsServiceProtocol
    
    func doSomething() async throws -> String {
        // Your service logic
        return "result"
    }
}
```

#### Step 2: Register in InjectableContainer+Ext

In `AppRoot/InjectableContainer+Ext.swift`:

```swift
func registerAll(defaults: UserDefaults = .standard) {
    // ... existing registrations
    
    store(MyService() as MyServiceProtocol)
}
```

#### Step 3: Use in ViewModel

```swift
@Observable
final class MyViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    // Inject service
    @ObservationIgnored
    @InjectableProperty private var myService: MyServiceProtocol
    
    func performAction() async {
        do {
            let result = try await myService.doSomething()
            // Handle result
        } catch {
            // Handle error
        }
    }
}
```

### Adding Shared Data to AppDataStore

In `Models/AppDataStore.swift`:

```swift
@Observable
final class AppDataStore {
    var counter = 0
    
    // Add your shared data
    var favorites: [String] = []
}
```

Read and write it from any ViewModel that injects `AppDataStore`.

### Best Practices

1. **Keep AppDataStore Light**: Only data that several screens share
2. **Use Services for Logic**: Business logic goes in services, not in AppDataStore or AppModel
3. **Inject Dependencies**: Always use `@InjectableProperty` for services
4. **Mark as @ObservationIgnored**: Services injected into ViewModels should be marked `@ObservationIgnored`
5. **Expose Computed Properties**: In ViewModels, expose AppDataStore properties as computed properties for SwiftUI observation

### Example: Complete Service Integration

```swift
// 1. Service Protocol
protocol ProfileServiceProtocol {
    func load() async throws -> Profile
}

// 2. Service Implementation
final class ProfileService: ProfileServiceProtocol {
    func load() async throws -> Profile {
        // Implementation
    }
}

// 3. Register in InjectableContainer+Ext
store(ProfileService() as ProfileServiceProtocol)

// 4. Use in ViewModel
@Observable
final class ProfileViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    @ObservationIgnored
    @InjectableProperty private var profileService: ProfileServiceProtocol
    
    private(set) var profile: LoadState<Profile> = .idle
    
    func load() async {
        profile = .loading
        profile = await LoadState.capture { try await profileService.load() }
    }
}
```

---

## Summary

### Quick Checklist for New Screen

**Protocol Requirements:**
- [ ] ViewModel conforms to `ScreenViewModel` protocol
- [ ] ViewModel has `Event` enum conforming to `ScreenEvent` protocol
- [ ] ViewModel has all required properties: `screenId`, `eventSubject`, `cancellables`
- [ ] View conforms to `ScreenView` protocol
- [ ] View has `typealias ViewModelType` and required initializer

**AppCoordinator Integration (4 places):**
- [ ] Add `ScreenId` case to `AppCoordinator.ScreenId` enum (Step 1)
- [ ] Add case to `buildView` method in `AppCoordinator` (Step 4)
- [ ] Add case to `createViewModel` method in `AppCoordinator` (Step 5)
- [ ] Implement factory method with event subscriptions in `AppCoordinator` (Step 6)

**Files to Create:**
- [ ] Create folder: `ViewsAndViewModels/{ScreenName}Screen/`
- [ ] Create ViewModel file: `ViewsAndViewModels/{ScreenName}Screen/{ScreenName}ViewModel.swift`
- [ ] Create View file: `ViewsAndViewModels/{ScreenName}Screen/{ScreenName}Screen.swift`

**Testing:**
- [ ] Test navigation to new screen
- [ ] Test event handling and navigation from ViewModel
- [ ] Test navigation back/dismiss

### Quick Checklist for New Child Coordinator

- [ ] Create `Coordinator/{Flow}Coordinator.swift`: `final class {Flow}Coordinator<ParentScreenId: ScreenIdentifiable>: ChildCoordinatorProtocol`, with its own `ScreenId` and `Event` enums
- [ ] Give it `observablePath` (as in `AppCoordinator`) and `screenId: ParentScreenId`, `eventSubject`, `cancellables` (as in a ViewModel)
- [ ] Add the flow's screens to it the same way as to `AppCoordinator` (`buildView`, `createViewModel`, factory methods)
- [ ] Send the flow's result with `eventSubject.send(...)`
- [ ] In the parent: a `ScreenId` case, a `ChildCoordinatorScreen` case in `buildView`, a `createViewModel` case and a factory method that creates the child and handles its events
- [ ] Start it with `presentFullCover(to:)` or `presentSheet(to:)`, never `navigate(to:)`

### Protocol Usage Summary

| Protocol | Where Used | Purpose | Key Requirements |
|----------|-----------|---------|------------------|
| `ScreenIdentifiable` | `AppCoordinator.ScreenId` enum | Ensures screen IDs are String-backed | Must be `Hashable`, `RawRepresentable` with `String` rawValue |
| `ScreenEvent` | ViewModel's `Event` enum | Marker for all ViewModel events | Empty protocol (just marker) |
| `ScreenViewModel` | All ViewModels | Defines ViewModel interface | Requires `screenId`, `eventSubject`, `cancellables`, `EventType` |
| `ScreenView` | All Views | Enables type-safe view creation | Requires `ViewModelType`, `init(viewModel:)` |
| `ChildCoordinatorProtocol` | Child coordinators | A coordinator that runs a flow for a parent, and is the flow's ViewModel in that parent | Everything `CoordinatorProtocol` and `ScreenViewModel` require |

### AppCoordinator Integration Points

When adding a new screen, you modify `AppCoordinator.swift` in exactly **4 locations**:

1. **ScreenId enum** (line ~23): Add your screen case
2. **buildView method** (line ~75): Map screen ID to view creation
3. **createViewModel method** (line ~111): Map screen ID to ViewModel factory
4. **Factory method** (line ~147+): Create ViewModel and subscribe to events

All other code (ViewModel, View) goes in separate files in `ViewsAndViewModels/`.

### Quick Checklist for New Service

- [ ] Create service protocol (optional but recommended)
- [ ] Create service implementation
- [ ] Register in `InjectableContainer+Ext`
- [ ] Inject in ViewModel using `@InjectableProperty`
- [ ] Mark injected service as `@ObservationIgnored`

---

This architecture provides a clean separation of concerns, making your app easy to maintain and extend. The coordinator handles all navigation, ViewModels handle business logic, and Views handle presentation.
