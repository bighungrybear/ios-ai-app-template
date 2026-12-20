# Spec: Recipe Box example app

Build **Recipe Box**, a recipe app with a guided cooking walkthrough, from the iOS template in this repository. It is the template's worked example, so clear code matters more than extra features.

Your app goes in a new folder, `Example_1/MyRecipeBox/`. A finished version is already in `Example_1/RecipeBox/`, to compare with yours when you are done.

Sections 3 to 7 say what to build. Sections 2 and 8 split the work into chunks that separate AI workers can build, some at the same time, each on the model and effort level named for it.

## 1. Ground rules

1. Read the repository's `README.md` ("For AI assistants") and `BasicTemplate/Doc/AI_ARCHITECTURE_AND_STANDARDS.md` first. Follow their rules. Read `BasicTemplate/Core/MVVM-C/` and `BasicTemplate/Coordinator/` before designing navigation.
2. Write only inside `Example_1/MyRecipeBox/`. Change nothing else in the repository. Do not read or copy from `Example_1/RecipeBox/`, the finished version: build from the template and this spec. Only temporary files go elsewhere, outside the repository: workers' copies of the app (2.4) and build output.
3. No third-party packages. No networking. All data is fake and local.
4. The deployment target stays iOS 17.6, so use no newer API without an availability check.
5. If this spec and the template's code disagree, follow the code and say so in your report.

## 2. How to run the build

### 2.1 Roles

- **Orchestrator:** the AI the user gave this spec to. It starts one worker per chunk in section 8, in the order of 2.3, checks each worker's result, and runs the full test suite after each wave. It writes no app code itself: it sends a failure back to the worker that owns the file, or starts a new worker for that chunk on the same model.
- **Worker:** an AI that builds one chunk. It starts with no memory of this conversation, so everything it needs is in this spec and the prompt in 2.5.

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
| 3 | 8.5 C4 Home screen | Medium | Medium | Standard screen with one async load |
| 3 | 8.6 C5 Recipe detail | Medium | Low | Simple screen, no async work |
| 3 | 8.7 C6 Cooking flow | Large | High | Child coordinator, rebuilt stack, timer and injected clock |
| 4 | 8.8 C7 Integration | Large | Medium | Joins every piece in `AppCoordinator` |
| 5 | 8.9 C8 UI tests | Medium | Medium | Needs the finished app and stable accessibility identifiers |
| 5 | 8.10 C9 Example README | Small | Low | Short write-up of finished code |
| End | Final review (orchestrator) | Large | High | Checks section 9 and the design rule in section 6 |

### 2.4 Rules for parallel workers

1. A worker creates or edits only the files its chunk owns. No two chunks in the same wave own the same file. If a worker needs a change elsewhere, it says so in its report instead of making it.
2. Chunks agree through the contracts in 8.1. A worker never changes a contract; if one is wrong, it reports that, and the orchestrator decides.
3. In a wave with more than one chunk, the orchestrator gives each worker a fresh copy of `Example_1/MyRecipeBox/` outside the repository, because workers that share one folder break each other's builds. File paths in section 8 then mean the same files inside the copy. A single worker can use `Example_1/MyRecipeBox/` itself.
4. Each worker also gets its own derived data path and its own installed iPhone simulator, given by ID because names can repeat. With too few simulators, workers only build (`build-for-testing`) and the orchestrator runs their tests.

   ```bash
   xcodebuild test -project RecipeBox.xcodeproj -scheme RecipeBox -destination 'platform=iOS Simulator,id=<simulator ID>' -derivedDataPath <derived data path> -parallel-testing-enabled NO -only-testing:RecipeBoxTests/<YourSuite>
   ```

5. When the orchestrator accepts a chunk, it copies back only the files the chunk owns or was allowed to change, and deletes there any of them that the worker removed. When the whole wave is copied back, it runs the full test suite in `Example_1/MyRecipeBox/`, then deletes the copies.
6. Each worker reports: files changed, tests run with results, contract problems, and anything it assumed.

### 2.5 Prompt for a worker

```text
You are building chunk <8.x> of Example_1/spec.md in this repository.
Read sections 1, 2.4 and 8.1, then your chunk and the sections it lists under "Spec".
Work in: <path to this worker's copy, or Example_1/MyRecipeBox/>. Edit only the files your chunk owns.
Your simulator ID: <id>. Your derived data path: <path>.
Finish with the report described in 2.4, item 6. Do not report a test as passing unless you ran it.
```

## 3. Set up the project

1. Copy `BasicTemplate.xcodeproj`, `BasicTemplate/` (without `Doc/`), `Config/`, `Unit Tests/`, `UI Tests/` and `LICENSE` into `Example_1/MyRecipeBox/`. Skip `xcuserdata/`.
2. Rename `BasicTemplate` to `RecipeBox` everywhere: project, targets, scheme, source folder, `@testable import`, file header comments and the logger subsystem fallback. Bundle IDs become `com.example.recipebox`, `.tests` and `.uitests`. The display name is "Recipe Box".
3. Keep the copyright and `SPDX-License-Identifier` lines on every file copied or adapted from the template.
4. The project uses file system synchronized groups, so new files in these folders join their target without editing `project.pbxproj`.
5. Remove the template parts this app does not use: `Core/Errors/` (`AppError`), `Core/State/` (`LoadState`) and their tests (`AppErrorTests` in `BasicTests.swift`). The recipes are local and cannot fail to load.

## 4. Data

`Models/`: `RecipeCategory`, `Recipe`, `Ingredient`, `RecipeStep`. Plain `nonisolated`, `Sendable` value types with stable string ids.

- A recipe has: name, one-line summary, servings, prep minutes, cook minutes, difficulty (easy, medium, hard), ingredients and steps. Total time is prep plus cook.
- An ingredient has a name and a quantity with its unit.
- A step has an instruction and an optional timer in seconds.

`Services/RecipeService.swift`: a protocol with an async, non-throwing method that returns the categories, and an in-memory implementation with a short delay (about 0.5 s). The delay is injectable so tests use zero.

Exactly three categories. Write realistic content: 4 to 10 ingredients and 3 to 8 steps per recipe, with a timer on the steps that involve waiting.

| Category | Recipes |
|---|---|
| Breakfast | Scrambled Eggs, Pancakes, Overnight Oats |
| Main Dishes | Tomato Pasta, Chicken Stir-Fry, Vegetable Curry, Beef Tacos, Baked Salmon |
| Desserts | Chocolate Mug Cake |

## 5. Screens

### 5.1 Home (replaces the placeholder)

- A list with one section per category and a row per recipe (name, total time, difficulty).
- Shows a progress view while the recipes load. The data is local and cannot fail to load, so there is no error message or Retry button.
- A toolbar menu "Cooking opens as" with Sheet, Full screen and Overlay. The choice is saved with `UserDefaultsService` (add a key). Default: Full screen.
- Replace the placeholder key `hasSeenWelcome` and its tests. Remove the template's debug flag support (`flagDefault` and the in-memory cache in `UserDefaultsService`): the example has no debug flags.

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

- Home: loading gives 3, 5 and 1 recipes, and runs only once.
- Each presentation setting fills the matching slot (sheet, full cover or overlay) and leaves the others empty; `finished` and `closed` empty it.
- Cooking flow: next and back change the stack; progress is saved on close, restored on resume and cleared on finish.
- Timer: start, pause, reset and expiry, using the injected clock.
- `registerAll()` provides everything the app resolves.

`InjectableContainer.current` is global and `@InjectableProperty` reads it on every access. In view models, take what you need from dependencies before the first `await`.

UI test: for each of the three presentation styles, open a recipe, start cooking, go to step 1, close, and check that Resume cooking appears.

## 8. Work chunks

All paths are under `Example_1/MyRecipeBox/`; `App/` means the source folder `Example_1/MyRecipeBox/RecipeBox/`. Each chunk writes the unit tests in section 7 for its own code, in its own test file.

### 8.1 Shared contracts

Workers rely on these names. Build to them exactly.

| Contract | Owner | Shape |
|---|---|---|
| Models | C2 | `RecipeCategory`, `Recipe`, `Ingredient`, `RecipeStep` as in section 4; `Recipe.id: String`, `Recipe.totalMinutes: Int`, `RecipeStep.timerSeconds: Int?` |
| Service | C2 | `protocol RecipeServiceProtocol { func categories() async -> [RecipeCategory] }`, implemented by `InMemoryRecipeService`, registered in `registerAll()` and `makePreview()`. |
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
- **Owns:** everything under `Example_1/MyRecipeBox/` (it creates the folder).
- **Done when:** the renamed app builds and the copied template tests pass; the search in section 9 finds only `hasSeenWelcome` and the placeholder Home text that mentions `Example_1/`. Chunks C2 and C4 replace them.

### 8.3 C2: Data, service and settings

- **Model:** Medium, medium effort. **Wave:** 2.
- **Spec:** section 4; the settings in 5.1; progress in 5.3; contracts Models, Service, Presentation setting and Cooking progress.
- **Owns:** `App/Models/` (new model files, `CookingPresentation.swift`, `AppDataStore.swift`), `App/Services/RecipeService.swift`, `App/Services/UserDefaultKeys.swift`, `App/Services/UserDefaultsService.swift`, `App/AppRoot/InjectableContainer+Ext.swift`, `App/AppRoot/InjectableContainer+Preview.swift`, `Unit Tests/BasicTests.swift`, `Unit Tests/FakeUserDefaultsService.swift`, `Unit Tests/RecipeServiceTests.swift`.
- **Notes:** replace the `hasSeenWelcome` key with `cookingPresentation`, update the tests that used it, and remove the debug flag support as in 5.1.
- **Done when:** the service returns 3 categories with 3, 5 and 1 recipes, and its tests pass.

### 8.4 C3: Overlay presentation

- **Model:** Large, high effort. **Wave:** 2.
- **Spec:** section 6; contract Overlay.
- **Owns:** `App/Coordinator/OverlayState.swift`, a new root view such as `App/Coordinator/AppRootView.swift`, `App/AppRoot/MainApp.swift`, `App/Coordinator/AppCoordinator.swift` (only the overlay property and its two methods), `Unit Tests/OverlayTests.swift`.
- **Done when:** a test view model presented with `presentOverlay` shows over Home in the running app and `dismissOverlay` removes it; tests cover both.

### 8.5 C4: Home screen

- **Model:** Medium, medium effort. **Wave:** 3.
- **Spec:** 5.1; contracts Service, Presentation setting and Home events.
- **Owns:** `App/ViewsAndViewModels/Home/`, `Unit Tests/HomeViewModelTests.swift`.
- **Done when:** the Home tests in section 7 pass and the previews show the list and loading states.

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

## 9. Done when

1. The app and all tests build and pass on an installed iPhone simulator (`xcrun simctl list devices available`):

   ```bash
   cd Example_1/MyRecipeBox
   xcodebuild test -project RecipeBox.xcodeproj -scheme RecipeBox -destination 'platform=iOS Simulator,id=<simulator ID>' -derivedDataPath <path> -resultBundlePath <new path>.xcresult -parallel-testing-enabled NO
   xcrun xcresulttool get test-results summary --path <path>.xcresult
   ```

   Take the test counts from the second command. The "Executed N tests" line of the first leaves out the Swift Testing tests.

2. Searching `Example_1/MyRecipeBox/` for `BasicTemplate`, `basictemplate`, `Basic Template`, `hasSeenWelcome`, `AppError` and `LoadState` finds nothing. Neither does searching its Swift files for `Example_`.
3. `git status` shows changes only under `Example_1/MyRecipeBox/`.
4. `Example_1/MyRecipeBox/README.md` explains in under a page how to run the app, how the cooking flow and its three presentation styles work, and where each template pattern appears.

The orchestrator runs these checks itself, then reviews the code against section 6. In the final report, give the model and effort each chunk ran on and how many retries it needed, then list what you built, what you assumed or changed from this spec, any place where the template or its guides were unclear or wrong, and the test results. Do not report success for anything you did not run.
