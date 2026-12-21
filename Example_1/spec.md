# Spec: Recipe Box

This file says **what** to build. [playbook.md](playbook.md) says how. Every requirement has a number, such as R4.2. Plans, tests and reports refer to these numbers. Never renumber or reuse one: a new requirement gets the next free number in its section.

Recipe Box is the template's worked example, so clear code matters more than extra features. A finished version is in `Example_1/RecipeBox/`, to compare with yours when you are done.

## 1. The app

- **R1.1** An iPhone app with recipes and a guided cooking walkthrough.
- **R1.2** Names: display name "Recipe Box"; project, target, scheme and source folder `RecipeBox`; bundle ID `com.example.recipebox`. The app goes in a new folder, `Example_1/MyRecipeBox/`.
- **R1.3** iOS 17.6 or later. Use no newer API without an availability check.
- **R1.4** No third-party packages and no networking. All data is fake and local.
- **R1.5** The app does not use the template's `AppError`, `LoadState` or debug flags (`flagDefault` and the in-memory cache in `UserDefaultsService`). The recipes are local and cannot fail to load, and the example has no debug flags.

## 2. Data

- **R2.1** `Models/` has `RecipeCategory`, `Recipe`, `Ingredient` and `RecipeStep`: plain `nonisolated`, `Sendable` value types with stable string ids.
- **R2.2** A recipe has a name, a one-line summary, servings, prep minutes, cook minutes, a difficulty (easy, medium, hard), ingredients and steps. Total time is prep plus cook.
- **R2.3** An ingredient has a name and a quantity with its unit. A step has an instruction and an optional timer in seconds.
- **R2.4** `Services/RecipeService.swift` has a protocol with an async, non-throwing method that returns the categories, and an in-memory implementation with a short delay (about 0.5 s). The delay is injectable, so tests use zero.
- **R2.5** Exactly three categories, with realistic content: 4 to 10 ingredients and 3 to 8 steps per recipe, and a timer on the steps that involve waiting.

| Category | Recipes |
|---|---|
| Breakfast | Scrambled Eggs, Pancakes, Overnight Oats |
| Main Dishes | Tomato Pasta, Chicken Stir-Fry, Vegetable Curry, Beef Tacos, Baked Salmon |
| Desserts | Chocolate Mug Cake |

## 3. Home

- **R3.1** Home replaces the template's placeholder screen. It is a list with one section per category and a row per recipe: name, total time and difficulty.
- **R3.2** It shows a progress view while the recipes load. There is no error message or Retry button (R1.5).
- **R3.3** A toolbar menu "Cooking opens as" offers Sheet, Full screen and Overlay. The choice is saved with `UserDefaultsService` under its own key. The default is Full screen.

## 4. Recipe detail

- **R4.1** Pushed from Home with the `Recipe` as a parameter, using `push(_:)`.
- **R4.2** Shows the summary, servings, prep, cook and total time, difficulty, ingredients and numbered steps.
- **R4.3** A prominent button: **Start cooking**, or **Resume cooking** when saved progress exists.

## 5. Cooking flow

- **R5.1** The flow is a child coordinator, `Coordinator/CookingCoordinator.swift`, that conforms to `ChildCoordinatorProtocol`, is created with one recipe, and has its own `ScreenId` cases:

| Screen | Contents |
|---|---|
| `prepare` (root) | Ingredient checklist and a Begin button |
| `step` | "Step 2 of 5", the instruction, a timer if the step has one (start, pause, reset), Back and Next. Each step is pushed with its index, so the same `ScreenId` appears on the stack more than once |
| `ingredients` | The ingredient list, presented as a sheet by the flow, from any step |
| `finished` | A completion message and a Done button |

- **R5.2** Every screen in the flow has a Close button. Closing keeps the progress; finishing clears it.
- **R5.3** Progress (recipe id to step index) lives in `AppDataStore`, in memory only. A recipe has an entry only while it has saved progress.
- **R5.4** Resuming rebuilds the stack up to the saved step, so Back works.
- **R5.5** The timer is computed from an end date, not by counting ticks, so it stays right after the app has been in the background. The clock is injected so tests control time. No notifications. Timers are discarded when the flow closes.
- **R5.6** The flow tells its parent only `finished` or `closed`.

## 6. Presenting the flow: sheet, full screen or overlay

This is the main design requirement.

- **R6.1** `CookingCoordinator` and its screens do not know how they are presented. Only `AppCoordinator` knows: it reads the saved setting (R3.3) when Start cooking is tapped, presents the same `CookingCoordinator` in that style (a child coordinator is its own ViewModel in the parent), and dismisses it the same way on `finished` or `closed`.
- **R6.2** Sheet and full screen use the existing `presentSheet(_:)` and `presentFullCover(_:)`.
- **R6.3** Overlay is new, because the template has none. A small `@Observable` `OverlayState` (the view model being shown, if any) is owned by `AppCoordinator`, with `presentOverlay(_:)` and `dismissOverlay()`. It is in the coordinator files, and `Core/` stays unchanged if possible.
  - `AppCoordinator` is not `@Observable`, so the state must live in the `@Observable` object or the view will not update.
  - It is rendered in a root view that applies `.overlay` **outside** the app's `CoordinatorView`, so the flow's `NavigationStack` is not nested inside another one. `MainApp` uses this root view.
- **R6.4** The overlay is a card with a margin over a dimmed background, so it looks different from a sheet. It animates in and out, blocks touches behind it and is marked modal for accessibility.
- **R6.5** The flow is never pushed with `navigate(to:)`.

## 7. Tests

- **R7.1** Unit tests (Swift Testing), with a fake or zero-delay service, cover:
  - Home: loading gives 3, 5 and 1 recipes, and runs only once.
  - Each presentation setting fills the matching slot (sheet, full cover or overlay) and leaves the others empty; `finished` and `closed` empty it.
  - Cooking flow: next and back change the stack; progress is saved on close, restored on resume and cleared on finish.
  - Timer: start, pause, reset and expiry, using the injected clock.
  - `registerAll()` provides everything the app resolves.
- **R7.2** A UI test, for each of the three presentation styles, opens a recipe, starts cooking, goes to step 1, closes, and checks that Resume cooking appears.

`InjectableContainer.current` is global and `@InjectableProperty` reads it on every access. In view models, take what you need from dependencies before the first `await`.

## 8. Done when

- **R8.1** The app builds without compiler warnings, and all tests pass.
- **R8.2** Searching `Example_1/MyRecipeBox/` for `hasSeenWelcome`, `AppError` and `LoadState` finds nothing, and neither does searching its Swift files for `Example_`.
- **R8.3** `Example_1/MyRecipeBox/README.md` explains in under a page how to run the app, how the cooking flow and its three presentation styles work, and where each template pattern appears.
