# Playbook: Recipe Box example app

Build **Recipe Box**, a recipe app with a guided cooking walkthrough, from the iOS template in this repository. It is the template's worked example, so clear code matters more than extra features.

Sections 3 to 7 say what to build. Sections 2 and 8 split the work into chunks that separate AI workers can build, some at the same time, each on the model and effort level named for it.

## 1. Ground rules

1. Read the repository's `README.md` ("For AI assistants") and `BasicTemplate/Doc/AI_ARCHITECTURE_AND_STANDARDS.md` first. Follow their rules. Read `BasicTemplate/Core/MVVM-C/` and `BasicTemplate/Coordinator/` before designing navigation.
2. Write only inside `Examples/RecipeBox/`. Change nothing else in the repository.
3. No third-party packages. No networking. All data is fake and local.
4. The deployment target stays iOS 17.6, so use no newer API without an availability check.
5. If this playbook and the template's code disagree, follow the code and say so in your report.

## 2. How to run this playbook

### 2.1 Roles

- **Orchestrator:** the AI that reads this playbook. It starts one worker per chunk in section 8, in the order of 2.3, checks each worker's result, and runs the full test suite after each wave. It writes no app code itself: it sends a failure back to the worker that owns the file, or starts a new worker for that chunk on the same model.
- **Worker:** an AI that builds one chunk. It starts with no memory of this conversation, so everything it needs is in this playbook and the prompt in 2.5.

If your tool cannot start other AIs, build the chunks yourself, one at a time, in the order of 2.3.

### 2.2 Models and effort

| Tier | Claude model | Use it for |
|---|---|---|
| Large | Claude Opus 5.5 | Design decisions, concurrency, navigation, review |
| Medium | Claude Sonnet 5.5 | Ordinary screens, services and tests that follow an existing pattern |
| Small | Claude Haiku 5.5 | Short, well-specified writing and mechanical checks |

With another AI tool, use its closest model for each tier. Effort means the tool's reasoning or thinking setting (low, medium, high); if the tool has none, ignore it.

### 2.3 Order of work

Chunks in the same wave run at the same time. A wave starts when the previous wave's tests pass.

| Wave | Chunk | Model | Effort | Why this tier |
|---|---|---|---|---|
| 1 | 8.2 C1 Project setup | Medium | Low | Mechanical, but renaming an Xcode project breaks easily |
| 2 | 8.3 C2 Data, service and settings | Medium | Medium | Follows existing patterns; defines types every later chunk uses |
| 2 | 8.4 C3 Overlay presentation | Large | High | New navigation code; SwiftUI presentation and observation pitfalls |
| 3 | 8.5 C4 Home screen | Medium | Medium | Standard screen with `LoadState` |
| 3 | 8.6 C5 Recipe detail | Medium | Low | Simple screen, no async work |
| 3 | 8.7 C6 Cooking flow | Large | High | Child coordinator, rebuilt stack, timer and injected clock |
| 4 | 8.8 C7 Integration | Large | Medium | Joins every piece in `AppCoordinator` |
| 5 | 8.9 C8 UI tests | Medium | Medium | Needs the finished app and stable accessibility identifiers |
| 5 | 8.10 C9 Example README | Small | Low | Short write-up of finished code |
| 6 | 8.11 C10 Port to the new child coordinator API | Medium | Medium | Precise spec and a reference to copy, but generics and memory tests need care |
| End | Final review (orchestrator) | Large | High | Checks section 9 and the design rule in section 6 |

### 2.4 Rules for parallel workers

1. A worker creates or edits only the files its chunk owns. No two chunks in the same wave own the same file. If a worker needs a change elsewhere, it says so in its report instead of making it.
2. Chunks agree through the contracts in 8.1. A worker never changes a contract; if one is wrong, it reports that, and the orchestrator decides.
3. Workers in the same wave share the folder, so each builds with its own derived data path and simulator. The orchestrator gives each a different installed iPhone simulator. With too few simulators, workers only build (`build-for-testing`) and the orchestrator runs their tests.

   ```bash
   xcodebuild -project RecipeBox.xcodeproj -scheme RecipeBox -derivedDataPath /tmp/RecipeBox-<chunk> -destination 'platform=iOS Simulator,name=<assigned iPhone>' test -only-testing:RecipeBoxTests/<YourSuite>
   ```

4. If the build fails only in a file another worker owns, wait for that worker to finish, then retry. If it still fails, report it.
5. Each worker reports: files changed, tests run with results, contract problems, and anything it assumed.

### 2.5 Prompt for a worker

```text
You are building chunk <8.x> of Examples/RecipeBox_playbook.md in this repository.
Read sections 1, 2.4 and 8.1, then your chunk and the sections it lists under "Spec".
Edit only the files your chunk owns. Your simulator: <iPhone name>. Your derived data path: /tmp/RecipeBox-<chunk>.
Finish with the report described in 2.4, item 5. Do not report a test as passing unless you ran it.
```

## 3. Set up the project

1. Copy `BasicTemplate.xcodeproj`, `BasicTemplate/` (without `Doc/`), `Config/`, `Unit Tests/`, `UI Tests/` and `LICENSE` into `Examples/RecipeBox/`. Skip `xcuserdata/`.
2. Rename `BasicTemplate` to `RecipeBox` everywhere: project, targets, scheme, source folder, `@testable import`, file header comments and the logger subsystem fallback. Bundle IDs become `com.example.recipebox`, `.tests` and `.uitests`. The display name is "Recipe Box".
3. Keep the copyright and `SPDX-License-Identifier` lines on every file copied or adapted from the template.
4. The project uses file system synchronized groups, so new files in these folders join their target without editing `project.pbxproj`.

## 4. Data

`Models/`: `RecipeCategory`, `Recipe`, `Ingredient`, `RecipeStep`. Plain `nonisolated`, `Sendable` value types with stable string ids.

- A recipe has: name, one-line summary, servings, prep minutes, cook minutes, difficulty (easy, medium, hard), ingredients and steps. Total time is prep plus cook.
- An ingredient has a name and a quantity with its unit.
- A step has an instruction and an optional timer in seconds.

`Services/RecipeService.swift`: a protocol with an async method that returns the categories, and an in-memory implementation with a short delay (about 0.5 s). The delay is injectable so tests use zero.

Exactly three categories. Write realistic content: 4 to 10 ingredients and 3 to 8 steps per recipe, with a timer on the steps that involve waiting.

| Category | Recipes |
|---|---|
| Breakfast | Scrambled Eggs, Pancakes, Overnight Oats |
| Main Dishes | Tomato Pasta, Chicken Stir-Fry, Vegetable Curry, Beef Tacos, Baked Salmon |
| Desserts | Chocolate Mug Cake |

## 5. Screens

### 5.1 Home (replaces the placeholder)

- A list with one section per category and a row per recipe (name, total time, difficulty).
- Uses `LoadState`: show a progress view while loading, and on failure the `AppError` message with a Retry button.
- A toolbar menu "Cooking opens as" with Sheet, Full screen and Overlay. The choice is saved with `UserDefaultsService` (add a key). Default: Full screen.
- Debug builds only: a toggle "Simulate load failure", backed by a debug flag (`flagDefault`). Changing it reloads.
- Replace the placeholder key `hasSeenWelcome` and its tests.

### 5.2 Recipe detail

- Pushed from Home with the `Recipe` as a parameter, using `push(_:)`.
- Shows summary, servings, prep, cook and total time, difficulty, ingredients and numbered steps.
- A prominent button: **Start cooking**, or **Resume cooking** when saved progress exists.

### 5.3 Cooking flow (a child coordinator)

`Coordinator/CookingCoordinator.swift` conforms to `ChildCoordinatorProtocol`, is created with one recipe, and has its own `ScreenId` cases:

| Screen | Contents |
|---|---|
| `prepare` (root) | Ingredient checklist and a Begin button |
| `step` | "Step 2 of 5", the instruction, a timer if the step has one (start, pause, reset), Back and Next. Each step is pushed with its index, so the same `ScreenId` appears on the stack more than once |
| `ingredients` | The ingredient list, presented as a sheet by the flow, from any step |
| `finished` | A completion message and a Done button |

- Every screen in the flow has a Close button. Closing keeps the progress; finishing clears it.
- Progress (recipe id to step index) lives in `AppDataStore`, in memory only.
- Resuming rebuilds the stack up to the saved step, so Back works.
- Compute the timer from an end date, not by counting ticks, so it stays right after the app is in the background. Inject the clock so tests control time. No notifications. Timers are discarded when the flow closes.
- The flow tells its parent only `finished` or `closed`.

## 6. Presenting the flow: sheet, full screen or overlay

This is the main design requirement. **`CookingCoordinator` and its screens must not know how they are presented.** Only `AppCoordinator` knows: it reads the saved setting when Start cooking is tapped, presents the same `CookingCoordinator` (a child coordinator is its own ViewModel in the parent) in that style, and dismisses it the same way on `finished` or `closed`.

- **Sheet and full screen** use the existing `presentSheet(_:)` and `presentFullCover(_:)`.
- **Overlay** is new, because the template has none. Add a small `@Observable` `OverlayState` (the view model being shown, if any), owned by `AppCoordinator`, with `presentOverlay(_:)` and `dismissOverlay()`. Put it in the coordinator files and leave `Core/` unchanged if you can.
  - `AppCoordinator` is not `@Observable`, so the state must live in the `@Observable` object or the view will not update.
  - Render it in a root view that applies `.overlay` **outside** the app's `CoordinatorView`, so the flow's `NavigationStack` is not nested inside another one. `MainApp` uses this root view.
  - Draw it as a card with a margin over a dimmed background, so it looks different from a sheet. It animates in and out, blocks touches behind it and is marked modal for accessibility.
- Never push the flow with `navigate(to:)`.

## 7. Tests

Unit tests (Swift Testing), with a fake or zero-delay service:

- Home: loading ends in `loaded` with 3, 5 and 1 recipes; the failure flag gives `failed`; retry recovers.
- Each presentation setting fills the matching slot (sheet, full cover or overlay) and leaves the others empty; `finished` and `closed` empty it.
- Cooking flow: next and back change the stack; progress is saved on close, restored on resume and cleared on finish.
- Timer: start, pause, reset and expiry, using the injected clock.
- `registerAll()` provides everything the app resolves.

`InjectableContainer.current` is global and `@InjectableProperty` reads it on every access. In view models, take what you need from dependencies before the first `await`.

UI test: for each of the three presentation styles, open a recipe, start cooking, go to step 1, close, and check that Resume cooking appears.

## 8. Work chunks

All paths are under `Examples/RecipeBox/`; `App/` means the source folder `Examples/RecipeBox/RecipeBox/`. Each chunk writes the unit tests in section 7 for its own code, in its own test file.

### 8.1 Shared contracts

Workers rely on these names. Build to them exactly.

| Contract | Owner | Shape |
|---|---|---|
| Models | C2 | `RecipeCategory`, `Recipe`, `Ingredient`, `RecipeStep` as in section 4; `Recipe.id: String`, `Recipe.totalMinutes: Int`, `RecipeStep.timerSeconds: Int?` |
| Service | C2 | `protocol RecipeServiceProtocol { func categories() async throws -> [RecipeCategory] }`, implemented by `InMemoryRecipeService`, registered in `registerAll()` and `makePreview()`. Throws when the debug flag `simulateLoadFailure` is on |
| Presentation setting | C2 | `nonisolated enum CookingPresentation: String, CaseIterable, Sendable { case sheet, fullScreen, overlay }`, saved under `UserDefaultKeys.cookingPresentation`; default `.fullScreen` |
| Cooking progress | C2 | `AppDataStore.cookingProgress: [String: Int]`: recipe id to step index. A key exists only while a recipe has saved progress |
| Overlay | C3 | `AppCoordinator.presentOverlay(_ viewModel: any ScreenViewModel)` and `dismissOverlay()`; the shown view model is `AppCoordinator.overlay.viewModel` |
| Home events | C4 | `HomeViewModel.Event`: `.openRecipe(Recipe)` |
| Detail | C5 | `RecipeDetailViewModel(screenId:recipe:)`; `Event`: `.startCooking(Recipe)` (also used to resume) |
| Cooking flow | C6 | `CookingCoordinator<ParentScreenId: ScreenIdentifiable>(screenId: ParentScreenId, recipe: Recipe)`, which resumes from `cookingProgress` on its own; `Event`: `.finished`, `.closed` |
| Screen ids | C7 | `AppCoordinator.ScreenId`: `home`, `recipeDetail`, `cooking` |

### 8.2 C1: Project setup

- **Model:** Medium, low effort. **Wave:** 1.
- **Spec:** section 3.
- **Owns:** everything under `Examples/RecipeBox/` (it creates the folder).
- **Done when:** the renamed app builds and the copied template tests pass; the name search in section 9 finds only `hasSeenWelcome`.

### 8.3 C2: Data, service and settings

- **Model:** Medium, medium effort. **Wave:** 2.
- **Spec:** section 4; the settings in 5.1; progress in 5.3; contracts Models, Service, Presentation setting and Cooking progress.
- **Owns:** `App/Models/` (new model files, `CookingPresentation.swift`, `AppDataStore.swift`), `App/Services/RecipeService.swift`, `App/Services/UserDefaultKeys.swift`, `App/AppRoot/InjectableContainer+Ext.swift`, `App/AppRoot/InjectableContainer+Preview.swift`, `Unit Tests/BasicTests.swift`, `Unit Tests/RecipeServiceTests.swift`.
- **Notes:** replace the `hasSeenWelcome` key with `cookingPresentation` and `simulateLoadFailure`, and update the tests that used it.
- **Done when:** the service returns 3 categories with 3, 5 and 1 recipes, throws when the flag is on, and its tests pass.

### 8.4 C3: Overlay presentation

- **Model:** Large, high effort. **Wave:** 2.
- **Spec:** section 6; contract Overlay.
- **Owns:** `App/Coordinator/OverlayState.swift`, a new root view such as `App/Coordinator/AppRootView.swift`, `App/AppRoot/MainApp.swift`, `App/Coordinator/AppCoordinator.swift` (only the overlay property and its two methods), `Unit Tests/OverlayTests.swift`.
- **Done when:** a test view model presented with `presentOverlay` shows over Home in the running app and `dismissOverlay` removes it; tests cover both.

### 8.5 C4: Home screen

- **Model:** Medium, medium effort. **Wave:** 3.
- **Spec:** 5.1; contracts Service, Presentation setting and Home events.
- **Owns:** `App/ViewsAndViewModels/Home/`, `Unit Tests/HomeViewModelTests.swift`.
- **Done when:** the Home tests in section 7 pass and the preview shows the list, loading and failure states.

### 8.6 C5: Recipe detail

- **Model:** Medium, low effort. **Wave:** 3.
- **Spec:** 5.2; contracts Cooking progress and Detail.
- **Owns:** `App/ViewsAndViewModels/RecipeDetail/`, `Unit Tests/RecipeDetailViewModelTests.swift`.
- **Done when:** the button reads Resume cooking exactly when `cookingProgress` has the recipe, it sends `.startCooking`, and tests cover both.

### 8.7 C6: Cooking flow

- **Model:** Large, high effort. **Wave:** 3.
- **Spec:** 5.3, the first rule of section 6; contracts Cooking progress and Cooking flow.
- **Owns:** `App/Coordinator/CookingCoordinator.swift`, `App/ViewsAndViewModels/Cooking/` (the four screens and the timer), `Unit Tests/CookingFlowTests.swift`, `Unit Tests/CookingTimerTests.swift`.
- **Notes:** the flow cannot run in the app until C7, so test it through its coordinator and previews.
- **Done when:** the cooking flow and timer tests in section 7 pass.

### 8.8 C7: Integration

- **Model:** Large, medium effort. **Wave:** 4.
- **Spec:** sections 5 and 6; all contracts.
- **Owns:** `App/Coordinator/AppCoordinator.swift`, `Unit Tests/NavigationTests.swift`. It may fix a contract mismatch in any file, and lists each such fix.
- **Done when:** Home opens a recipe, the detail screen starts and resumes cooking in all three styles, `finished` and `closed` dismiss the same way, and the presentation tests in section 7 pass.

### 8.9 C8: UI tests

- **Model:** Medium, medium effort. **Wave:** 5.
- **Spec:** the UI test in section 7.
- **Owns:** `UI Tests/`. It may add accessibility identifiers to views, and lists them.
- **Done when:** the UI tests pass with `-parallel-testing-enabled NO`.

### 8.10 C9: Example README

- **Model:** Small, low effort. **Wave:** 5.
- **Spec:** item 4 of section 9.
- **Owns:** `README.md`.
- **Done when:** the README is under a page and every file path in it exists.

### 8.11 C10: Port to the new child coordinator API

- **Model:** Medium, medium effort. **Wave:** 6, alone.
- **When:** only if `Examples/RecipeBox/` was built before the template dropped `ChildCoordinatorViewModel`. A child coordinator is now itself the ViewModel its parent presents. RecipeBox has its own copy of the template's core files and still uses the old wrapper. Before the template changed, those copies were identical to the template's apart from the `RecipeBox` name in the file header and import.
- **Spec:** read these first, as the reference for the new API. Their paths are from the repository root:
  - `BasicTemplate/Core/MVVM-C/ScreenViewModel.swift` (associated type renamed to `ScreenIdType`)
  - `BasicTemplate/Core/MVVM-C/ChildCoordinatorProtocol.swift` (now `CoordinatorProtocol` + `ScreenViewModel`; its header has the step list)
  - `BasicTemplate/Coordinator/ChildCoordinatorScreen.swift` (one generic parameter: the child)
  - `Unit Tests/ChildCoordinatorTests.swift`
  - `BasicTemplate/Doc/COORDINATOR_GUIDE.md`, section "Child Coordinators (Subcoordinators)"
- **Owns:** everything under `Examples/RecipeBox/`. Change nothing outside it.
- **Contract:** Cooking flow in 8.1, which already shows the new shape. The old one was `CookingCoordinator(recipe: Recipe)`; its events and resuming stay the same.
- **Steps:**
  1. Bring the four Swift files above (not the guide) over to RecipeBox's copies, keeping RecipeBox's header name, `@testable import`, and its one wording difference in the `ChildCoordinatorProtocol` header. Delete `App/Core/MVVM-C/ChildCoordinatorViewModel.swift`.
  2. Make `CookingCoordinator` generic over the parent's screen IDs (`CookingCoordinator<ParentScreenId: ScreenIdentifiable>`) and give it `screenId: ParentScreenId` and `cancellables`, as in the guide's `OnboardingCoordinator`. Keep its existing init parameters.
  3. Update `AppCoordinator` (`buildView` and the cooking factory method) and every test that uses `ChildCoordinatorViewModel` or `.child` (`NavigationTests`, `CookingFlowTests`) so they use the coordinator directly. Keep what each test checks; only change how it reaches the coordinator.
  4. Update `README.md` where it describes the wrapper.
- **Notes:** keep the code style of the surrounding files, including comments and indented blank lines. Do not change behaviour, the three presentation styles (sheet, full screen, overlay), or anything else.
- **Done when:**
  1. Searching `Examples/RecipeBox/` for `ChildCoordinatorViewModel` finds nothing.
  2. All unit and UI tests pass with the command in item 1 of section 9.
  3. `git status` shows no changes outside `Examples/RecipeBox/` beyond those already there.
- **Report:** what changed, the test results, and anything in the template's guide that was unclear or wrong.

## 9. Done when

1. The app and all tests build and pass on an installed iPhone simulator (`xcrun simctl list devices available`):

   ```bash
   cd Examples/RecipeBox
   xcodebuild -project RecipeBox.xcodeproj -scheme RecipeBox -destination 'platform=iOS Simulator,name=<installed iPhone>' test -parallel-testing-enabled NO
   ```

2. Searching `Examples/RecipeBox/` for `BasicTemplate`, `basictemplate`, `Basic Template` and `hasSeenWelcome` finds nothing.
3. `git status` shows changes only under `Examples/RecipeBox/`.
4. `Examples/RecipeBox/README.md` explains in under a page how to run the app, how the cooking flow and its three presentation styles work, and where each template pattern appears.

The orchestrator runs these checks itself, then reviews the code against section 6. In the final report, give the model and effort each chunk ran on and how many retries it needed, then list what you built, what you assumed or changed from this playbook, any place where the template or its guides were unclear or wrong, and the test results. Do not report success for anything you did not run.
