//
//  QUICK_REFERENCE.md
//  iOS App Template (Basic)
//

# Coordinator Pattern Quick Reference

> **AI developers:** Start with [AI_INTEGRATION_GUIDE.md](./AI_INTEGRATION_GUIDE.md), then read [AI_ARCHITECTURE_AND_STANDARDS.md](./AI_ARCHITECTURE_AND_STANDARDS.md) before using this guide.

## File Structure Template

**IMPORTANT: Each screen must have its own folder in ViewsAndViewModels/**

```
ViewsAndViewModels/
└── {ScreenName}Screen/              # ← Create this folder first
    ├── {ScreenName}Screen.swift      # View file
    └── {ScreenName}ViewModel.swift   # ViewModel file
```

**Steps:**
1. Create folder: `ViewsAndViewModels/MyNewScreen/`
2. Create ViewModel: `MyNewScreen/MyNewViewModel.swift`
3. Create View: `MyNewScreen/MyNewScreen.swift`

## ViewModel Template

```swift
import SwiftUI
import Combine

@Observable
final class {ScreenName}ViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    // MARK: Type
    enum Event: ScreenEvent {
        case navigateToSomewhere
        case dismissed
    }
    
    // MARK: Properties
    let screenId: ScreenId
    var eventSubject = PassthroughSubject<Event, Never>()
    var cancellables = Set<AnyCancellable>()
    
    // Your properties
    var isLoading: Bool = false
    
    // MARK: Dependencies
    @ObservationIgnored
    @InjectableProperty private var appModel: AppModel
    @ObservationIgnored
    @InjectableProperty private var someService: SomeServiceProtocol
    
    // MARK: Initialization
    init(screenId: ScreenId) {
        self.screenId = screenId
    }
    
    // MARK: Methods
    func doSomething() {
        eventSubject.send(.navigateToSomewhere)
    }
    
    func refresh() { }
}
```

## View Template

```swift
import SwiftUI

struct {ScreenName}Screen<ScreenId: ScreenIdentifiable>: ScreenView {
    typealias ViewModelType = {ScreenName}ViewModel<ScreenId>
    
    @State private var viewModel: {ScreenName}ViewModel<ScreenId>
    
    var body: some View {
        VStack {
            // Your UI here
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

## Coordinator Registration (3 Places)

### 1. ScreenId Enum
```swift
enum ScreenId: String, ScreenIdentifiable {
    case myNewScreen
}
```

### 2. buildView Method
```swift
case .myNewScreen:
    MyNewScreen<ScreenId>.from(viewModel: viewModel)
```

### 3. createViewModel Method
```swift
case .myNewScreen:
    return createMyNewViewModel()
```

### 4. Factory Method
```swift
private func createMyNewViewModel() -> MyNewViewModel<ScreenId> {
    var viewModel = MyNewViewModel<ScreenId>(screenId: .myNewScreen)
    
    subscribeToViewModelEvents(&viewModel) { [weak self] event in
        switch event {
        case .navigateToSomewhere:
            self?.navigate(to: .someScreen)
        case .dismissed:
            self?.navigateBack()
        }
    }
    
    return viewModel
}
```

## Service Template

```swift
// 1. Protocol (optional)
protocol MyServiceProtocol {
    func doSomething() async throws -> Result
}

// 2. Implementation
final class MyService: MyServiceProtocol {
    @InjectableProperty private var userDefaults: UserDefaultsServiceProtocol
    
    func doSomething() async throws -> Result {
        // Implementation
    }
}

// 3. Register in InjectableContainer+Ext.swift (registerAll)
store(MyService() as MyServiceProtocol)

// 4. Use in ViewModel
@ObservationIgnored
@InjectableProperty private var myService: MyServiceProtocol
```

## Navigation Methods

```swift
// Push new screen
coordinator.navigate(to: .someScreen)

// Pop current screen
coordinator.navigateBack()

// Pop to specific screen
coordinator.navigateBack(to: .home)

// Clear entire stack
coordinator.navigateToRoot()

// Present sheet
coordinator.presentSheet(to: .someScreen)

// Present full cover
coordinator.presentFullCover(to: .someScreen)

// Dismiss
coordinator.dismissSheet()
coordinator.dismissFullCover()
```

A flow with its own start and end (onboarding, sign in) can run in a child coordinator, presented as a sheet or full screen cover: see COORDINATOR_GUIDE.md, Child Coordinators.

## Shared Data (AppDataStore) and Settings

```swift
// Inject
@ObservationIgnored
@InjectableProperty private var store: AppDataStore
@ObservationIgnored
@InjectableProperty private var userDefaults: UserDefaultsServiceProtocol

// Shared in-memory data (`counter` is an example; declare it in AppDataStore first)
var counter: Int { store.counter }
store.counter += 1

// Saved settings (add the key to UserDefaultKeys first)
userDefaults.set(true, forKey: .hasSeenWelcome)
let seen = userDefaults.bool(forKey: .hasSeenWelcome)
```

## Loading Data and Errors

```swift
private(set) var profile: LoadState<Profile> = .idle

func load() async {
    profile = .loading
    profile = await LoadState.capture { try await profileService.load() }  // errors become AppError
}
```

## Common Patterns

### Emitting Events
```swift
eventSubject.send(.someEvent)
```

### Subscribing to Events (in Coordinator)
```swift
subscribeToViewModelEvents(&viewModel) { [weak self] event in
    switch event {
    case .someEvent:
        self?.navigate(to: .someScreen)
    }
}
```

### Accessing Coordinator from View
```swift
@Environment(\.coordinator) private var coordinator
```

### Exposing Shared Data in ViewModel
```swift
var counter: Int {
    store.counter
}
```
