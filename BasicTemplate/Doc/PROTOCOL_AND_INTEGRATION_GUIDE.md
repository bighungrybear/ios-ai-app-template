//
//  PROTOCOL_AND_INTEGRATION_GUIDE.md
//  iOS App Template (Basic)
//

# Protocol Usage & AppCoordinator Integration Guide

> **AI developers:** Start with [AI_INTEGRATION_GUIDE.md](./AI_INTEGRATION_GUIDE.md), then read [AI_ARCHITECTURE_AND_STANDARDS.md](./AI_ARCHITECTURE_AND_STANDARDS.md) before using this guide.

## What This Guide Covers

1. How to hook up new views and ViewModels into `AppCoordinator.swift`
2. What protocols are needed and how to use them

## Quick Reference: 4 Integration Points in AppCoordinator.swift

When adding a new screen, you modify `AppCoordinator.swift` in **exactly 4 places**:

### 1. ScreenId Enum
```swift
enum ScreenId: String, ScreenIdentifiable {
    case myNewScreen  // ← ADD HERE
}
```

### 2. buildView Method
```swift
func buildView(viewModel: (any ScreenViewModel)?) -> some View {
    switch viewModel?.screenId as? ScreenId {
    case .myNewScreen:  // ← ADD CASE HERE
        MyNewScreen<ScreenId>.from(viewModel: viewModel)
    }
}
```

### 3. createViewModel Method
```swift
func createViewModel(for destination: ScreenId) -> (any ScreenViewModel)? {
    switch destination {
    case .myNewScreen:  // ← ADD CASE HERE
        return createMyNewViewModel()
    }
}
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

## Protocol Requirements

### For ViewModels

**IMPORTANT: Create a folder first!**

Each screen must have its own folder in `ViewsAndViewModels/`:
1. Create folder: `ViewsAndViewModels/MyScreen/`
2. Create file: `ViewsAndViewModels/MyScreen/MyViewModel.swift`

**Must conform to `ScreenViewModel` protocol:**

```swift
@Observable
final class MyViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    // 1. Event enum (must conform to ScreenEvent)
    enum Event: ScreenEvent {
        case navigateToSomewhere
        case dismissed
    }
    
    // 2. Required properties
    let screenId: ScreenId
    var eventSubject = PassthroughSubject<Event, Never>()
    var cancellables = Set<AnyCancellable>()
    
    // 3. Required initializer
    init(screenId: ScreenId) {
        self.screenId = screenId
    }
    
    // 4. Emit events like this:
    func doSomething() {
        eventSubject.send(.navigateToSomewhere)
    }
}
```

### For Views

**Create in the same folder as the ViewModel:**

Create file: `ViewsAndViewModels/MyScreen/MyScreen.swift` (same folder as ViewModel)

**Must conform to `ScreenView` protocol:**

```swift
struct MyScreen<ScreenId: ScreenIdentifiable>: ScreenView {
    // 1. Required typealias
    typealias ViewModelType = MyViewModel<ScreenId>
    
    // 2. Required @State property
    @State private var viewModel: MyViewModel<ScreenId>
    
    // 3. Required initializer
    init(viewModel: MyViewModel<ScreenId>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
    
    var body: some View {
        // Your UI
    }
}
```

## Why These Protocols?

| Protocol | Purpose | Where Used |
|----------|---------|------------|
| `ScreenIdentifiable` | Ensures screen IDs are String-backed enums | `AppCoordinator.ScreenId` enum |
| `ScreenEvent` | Marker protocol for ViewModel events | ViewModel's `Event` enum |
| `ScreenViewModel` | Defines ViewModel interface | All ViewModels |
| `ScreenView` | Enables type-safe view creation | All Views |

## How Protocol Methods Work

### ScreenViewModel Protocol

The protocol requires:
- `screenId`: Identifies which screen this ViewModel belongs to
- `eventSubject`: Used to emit events (`eventSubject.send(.someEvent)`)
- `eventPublisher`: Public publisher (auto-provided, wraps `eventSubject`)
- `cancellables`: Stores Combine subscriptions

**Default implementations provided:**
- `eventPublisher` - automatically wraps `eventSubject`
- `refresh()` - empty method you can override

### ScreenView Protocol

The protocol requires:
- `typealias ViewModelType`: Specifies your ViewModel type
- `init(viewModel:)`: Initializer taking your ViewModel

**Default implementation provided:**
- `static func from(viewModel:)` - Factory method that safely converts protocol-typed ViewModel to your concrete ViewModel type

## Event Flow Explained

```
1. User Action in View
   ↓
2. ViewModel Method Called
   ↓
3. ViewModel Emits Event: eventSubject.send(.someEvent)
   ↓
4. Coordinator Receives Event (via subscribeToViewModelEvents)
   ↓
5. Coordinator Performs Navigation: navigate(to: .someScreen)
   ↓
6. ObservablePath Updates Navigation Stack
   ↓
7. SwiftUI Shows New Screen
```

## Complete Example

See `COORDINATOR_GUIDE.md` section "Complete Example: Adding a Profile Screen" for a full working example showing all pieces together.

## Common Issues

**Issue**: "Type 'MyViewModel' does not conform to protocol 'ScreenViewModel'"
- **Fix**: Make sure you have all required properties: `screenId`, `eventSubject`, `cancellables`

**Issue**: "Cannot convert value of type 'any ScreenViewModel' to 'MyViewModel'"
- **Fix**: Use `MyScreen<ScreenId>.from(viewModel: viewModel)` in `buildView`, not direct initialization

**Issue**: "Events not being received by coordinator"
- **Fix**: Make sure you call `subscribeToViewModelEvents` in your factory method

**Issue**: "Screen not appearing when navigating"
- **Fix**: Check all 4 integration points in AppCoordinator are correct

---

For detailed explanations, see `COORDINATOR_GUIDE.md`.
