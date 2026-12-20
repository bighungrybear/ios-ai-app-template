# Recipe Box

A recipe app with a guided cooking walkthrough. It is the worked example for the template. Read the template's [guide](../../README.md) first. All data is fake and local, with no packages and no network.

## 1. Run the app and its tests

Requirements: Xcode 26 or later, iOS 17.6 or later.

1. Open `RecipeBox.xcodeproj` and select the scheme `RecipeBox`.
2. To run on a device, set your own Team under Signing & Capabilities. The project ships with no Team.

To run the tests from the terminal, pick an installed simulator. Run these commands from the repository root:

```bash
xcrun simctl list devices available
cd "Examples/RecipeBox"
xcodebuild -project RecipeBox.xcodeproj -scheme RecipeBox -destination 'platform=iOS Simulator,name=<installed iPhone>' test -parallel-testing-enabled NO
```

## 2. The cooking flow

Cooking a recipe is a child coordinator, `CookingCoordinator`. It has four screens: prepare, one screen per step, ingredients (a sheet over a step), and finished.

`CookingCoordinator` is itself the view model its parent presents: it has a `screenId` that is the flow's case in `AppCoordinator.ScreenId`, and `AppCoordinator` creates it in a factory method like any other view model.

The flow does not know how it is shown. It only sends `.finished` or `.closed` to its parent. Its progress is the step on top of its stack, saved to `AppDataStore` on every stack change.

Only `AppCoordinator` reads the setting, presents the flow, and dismisses it. Its "Cooking Flow" extension does this. The setting has three values:

| Style | How it is shown | Code |
|---|---|---|
| Sheet | `presentSheet` | [AppCoordinator.swift](RecipeBox/Coordinator/AppCoordinator.swift) |
| Full screen | `presentFullCover` (the default) | [AppCoordinator.swift](RecipeBox/Coordinator/AppCoordinator.swift) |
| Overlay | `presentOverlay`, a card over the app | [AppRootView.swift](RecipeBox/Coordinator/AppRootView.swift) |

The overlay is drawn outside the main `NavigationStack`, because SwiftUI does not support a stack inside another stack. Its state is in [OverlayState.swift](RecipeBox/Coordinator/OverlayState.swift). The user picks the style on Home.

Progress is kept in `AppDataStore`, in memory only. It is lost when the app quits. The presentation setting is the only value saved to disk. The debug flag lives in memory, exists only in debug builds, and resets on every launch.

## 3. Where each template pattern appears

Paths are relative to `Examples/RecipeBox/`.

| Pattern | File |
|---|---|
| Screen and view model pair | [HomeViewModel.swift](RecipeBox/ViewsAndViewModels/Home/HomeViewModel.swift), [HomeScreen.swift](RecipeBox/ViewsAndViewModels/Home/HomeScreen.swift) |
| Push a screen with a parameter | [RecipeDetailViewModel.swift](RecipeBox/ViewsAndViewModels/RecipeDetail/RecipeDetailViewModel.swift), `createRecipeDetailViewModel` in [AppCoordinator.swift](RecipeBox/Coordinator/AppCoordinator.swift) |
| Child coordinator | [CookingCoordinator.swift](RecipeBox/Coordinator/CookingCoordinator.swift), [ChildCoordinatorProtocol.swift](RecipeBox/Core/MVVM-C/ChildCoordinatorProtocol.swift) |
| Dependency registration | [InjectableContainer+Ext.swift](RecipeBox/AppRoot/InjectableContainer+Ext.swift), [InjectableContainer.swift](RecipeBox/Core/Injection/InjectableContainer.swift) |
| Service behind a protocol | [RecipeService.swift](RecipeBox/Services/RecipeService.swift) |
| LoadState and AppError | [LoadState.swift](RecipeBox/Core/State/LoadState.swift), [AppError.swift](RecipeBox/Core/Errors/AppError.swift), used in [HomeViewModel.swift](RecipeBox/ViewsAndViewModels/Home/HomeViewModel.swift) |
| Shared data | [AppDataStore.swift](RecipeBox/Models/AppDataStore.swift) |
| Saved setting | [CookingPresentation.swift](RecipeBox/Models/CookingPresentation.swift), [UserDefaultsService.swift](RecipeBox/Services/UserDefaultsService.swift) |
| Debug flag | [UserDefaultKeys.swift](RecipeBox/Services/UserDefaultKeys.swift), `simulateLoadFailure` in [RecipeService.swift](RecipeBox/Services/RecipeService.swift) |
| Injected clock | `now` in [CookingTimer.swift](RecipeBox/ViewsAndViewModels/Cooking/Timer/CookingTimer.swift) |
| Unit tests | [CookingTimerTests.swift](Unit%20Tests/CookingTimerTests.swift), [ChildCoordinatorTests.swift](Unit%20Tests/ChildCoordinatorTests.swift) |
| UI tests | [UITests.swift](UI%20Tests/UITests.swift) |
