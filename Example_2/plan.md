# Plan: BJJ Drill Sergeant

Built from [spec.md](spec.md) by following [playbook.md](playbook.md). **State: built and checked on 2026-12-20. All 193 tests pass.**

## 1. Assumptions and gaps

### 1.1 Open question (solved)

1. **Design frames:** Figma's call limit was reached after 2 of the 12 frames. The user saved all 12 as PNGs in a `BJJ Design Frames/` folder next to the repository, outside it. File names start with the screen and end with the Figma node ID.
2. Read them from there. Do not call Figma again and do not copy them into the repository.
3. Phone frames are 370 × 800 px for a 393 × 852 pt design: multiply measured sizes by 1.06. Edit profile is 306 × 800 px for 393 × 1029 pt: multiply by 1.29. Take colors from the spec, not from the pictures.

### 1.2 What the template does not offer

| Need | Solution |
|---|---|
| Tabs | One `AppCoordinator` per tab (it already takes a `root`), owned by a new `TabCoordinator`. All four stay alive, so each keeps its stack (R3.2). |
| The kit's flat light purple tab bar | Our own bar, because the system bar draws its own background on iOS 26 and later. It has VoiceOver tab traits. |
| Saving records | A small `StorageService` that writes JSON files. `UserDefaultsService` is then unused and is removed with its tests. |
| Fixed time in tests | An `AppClock` (now and calendar) in the container. |
| Parallel workers in one project | Each worker gets its own copy of the app outside the repository. The orchestrator copies back only the files that the chunk owns. |

### 1.3 Assumptions about the spec

1. **Picture crop (R2.4):** the "wide" rule does not work for exercise 14, whose picture is a square with black bars at the sides (60 px each), and leaves thin dark edges on 18. These two get an extra side crop: 60 and 6 px.
2. **Large picture (R7.1):** a tall video fills the kit's tall card (about 7:10), so its top and bottom are trimmed a little. A wide video gets a 16:9 card, because the tall card would cut off most of it.
3. **Opening a video (R7.2):** the `https` link is opened. iOS hands it to YouTube if it is installed, otherwise to the browser.
4. **Double tap (R6.2):** taps within 1 second of a counted tap are ignored. The message "Saved to your log" shows near the button and is read by VoiceOver.
5. **Home (R4.2, R4.3):** the banner switches to the Workouts tab as you left it. "Recommended" is a row that scrolls sideways, with the kit's small cards.
6. **Tabs:** tapping the tab you are on does nothing.
7. **Selected filter (R5.1):** the Workouts frame shows two lime chips at once. As in the Search and Favorites frames, the selected one is lime and the others white.
8. **Selected tab (R14.4):** a purple pill behind the white icon and label.
9. **Deleting a routine (R8.5):** a trash button on its card. If the routine is open in another tab, that screen stays usable.
10. **Routine names** need not be unique. An exercise can be picked once per routine.
11. **Search (R10):** a typed word matches anywhere inside a word ("shrimp" finds "Shrimping"). The words may be spread over name and summary. Results whose name contains every word come first, before all the others (R10.3). Within each of those two groups the order is workouts, routines, exercises.
12. **Log (R9):** changing month clears the selected day. Any day can be tapped. Dates use the device's current time zone.
13. **Weight (R12.3):** kg unless the device uses US units. Decimals are allowed. With no weight, Profile shows "–" and calories use 75 kg. The name is trimmed like a routine name.
14. **If saving to disk fails,** the error is logged and the data stays until the app closes. The spec asks for no error screen.
15. **Pictures:** iOS may keep loaded pictures in its normal web cache. This is not counted as saved data (R13.3).
16. **Images:** the app icon is scaled from 1254 to the required 1024 px, and the photos to 1200 px wide to keep the app small. The originals stay untouched.
17. **iOS 17.6 (R1.3)** can only be checked by the compiler. The oldest simulator installed is iOS 26.1.
18. The template's launch-performance test is removed.

### 1.4 Checked

All 18 videos and pictures exist, and all eight image files are there. The three calorie examples in R2.8 are correct.

## 2. Design

### 2.1 Screens

| Screen | Opens |
|---|---|
| Home (tab) | Workout, Workouts tab, Search, Profile |
| Workouts (tab) | Workout, Search, Profile |
| Routines (tab) | Workout, create flow (full screen), Search, Profile |
| Log (tab) | Search, Profile |
| Workout | Exercise |
| Exercise | YouTube |
| Search, Favorites | Workout, Exercise |
| Profile | Edit profile, Favorites |
| Create flow (child coordinator) | Pick exercises → Name and save |

Screens open in the tab they were opened from. First screens draw their own header (purple title, search and profile buttons). Pushed screens use the system navigation bar, which keeps the swipe back.

### 2.2 Data

`Catalog` holds the fixed content. `AppDataStore` is the one observable source for routines, log, favorites and profile; it saves each change through `StorageService`. Views read it through their ViewModels, so stars and calories change everywhere at once.

### 2.3 Look

Colors from R14.3 in the asset catalog; system font with text styles. Seen in the kit: 35 pt side margins, cards with about 20 pt corners, white list cards with the picture on the right, the star at the picture's top right, lime section titles, and full-width light purple bands.

## 3. Contracts

Types are `nonisolated` value types unless they are classes. Asset names are the image file names without extension.

### 3.1 Models (chunk 2)

```swift
enum Level: String, CaseIterable { case beginner, intermediate, advanced; var title: String }
enum VideoShape { case tall, wide }
struct Exercise: Identifiable, Hashable {
    let id: Int                       // number in R2.2
    let name, amount: String; let minutes, intensity: Int
    let summary, videoID, channel: String; let shape: VideoShape; let sideBar: CGFloat
    var videoURL: URL; var pictureURL: URL
    var pictureCrop: CGRect           // in the 480 × 360 picture
}
struct Workout: Identifiable, Hashable {
    let id, name, summary, imageName: String; let level: Level; let exercises: [Exercise]
}
struct Routine: Identifiable, Hashable, Codable { let id: UUID; let name: String; let exerciseIDs: [Int]; let createdAt: Date
    var exercises: [Exercise] }
struct LogEntry: Identifiable, Hashable, Codable { let id: UUID; let name: String; let minutes, calories: Int; let finishedAt: Date }
struct Profile: Equatable, Codable { var name = ""; var weightKg: Double? }
enum Favorite: Hashable, Codable { case workout(String), exercise(Int) }
enum WorkoutItem: Hashable { case builtIn(Workout), routine(Routine)
    var name: String; var exercises: [Exercise]; var minutes: Int }
enum Catalog { static let exercises: [Exercise]; static let workouts: [Workout]; static let recommended: [Workout]
    static func workouts(for: Level) -> [Workout]; static func exercise(id: Int) -> Exercise?; static func workout(id: String) -> Workout? }
enum Calories { static func estimate(_ exercises: [Exercise], weightKg: Double?) -> Int }
enum WeightUnit { case kilograms, pounds; init(locale: Locale); var symbol: String
    func fromKg(_: Double) -> Double; func toKg(_: Double) -> Double }
enum Format { static func minutes(_: Int) -> String; static func calories(_: Int) -> String }   // "15 min", "95 kcal"
```

### 3.2 Data and services (chunk 2)

```swift
protocol StorageServiceProtocol { func load<T: Decodable>(_: T.Type, from: StorageFile) -> T?; func save<T: Encodable>(_: T, to: StorageFile) }
enum StorageFile: String { case routines, log, favorites, profile }
final class FileStorageService: StorageServiceProtocol { init(directory: URL) }
protocol VideoOpenerProtocol { func open(_ url: URL) }
struct AppClock { var now: () -> Date; var calendar: () -> Calendar }
@Observable final class AppDataStore {
    init(storage: StorageServiceProtocol, clock: AppClock)
    private(set) var routines: [Routine]      // newest first
    private(set) var log: [LogEntry]          // newest first
    private(set) var favorites: [Favorite]    // last added first
    private(set) var profile: Profile
    func addRoutine(name: String, exerciseIDs: [Int]); func deleteRoutine(id: UUID)
    func logFinished(_ item: WorkoutItem)     // copies name, minutes and calories
    func isFavorite(_: Favorite) -> Bool; func toggleFavorite(_: Favorite)
    func saveProfile(_: Profile); func calories(_ exercises: [Exercise]) -> Int
}
```

### 3.3 Shared views (chunk 3)

They take plain values, so they do not depend on chunk 2.

```swift
// Colors: Color.appBackground, .appPurple, .appLightPurple, .appLime. Xcode generates them from the asset catalog.
struct ExercisePicture: View { init(url: URL, crop: CGRect) }            // fills its frame; placeholder
struct StarButton: View { init(isOn: Bool, itemName: String, id: String, action: @escaping () -> Void) }
struct FilterChips<Value: Hashable>: View { init(_ options: [(Value, String)], selection: Binding<Value>) }
struct StatLabel: View { init(_ text: String, systemImage: String) }
struct WideCard<Picture: View, Details: View>: View                      // white card, picture on the right
struct SmallCard<Picture: View, Details: View>: View                     // dark card with white border
struct PillRow<Leading: View, Content: View, Trailing: View>: View       // white capsule: workout exercises, log entries
struct TabHeader: View { init(title: String, subtitle: String?, onSearch: @escaping () -> Void, onProfile: @escaping () -> Void) }
struct PrimaryButtonStyle: ButtonStyle
struct EmptyMessage: View { init(_ text: String, systemImage: String) }
```

Added by chunk 3: `CoverPicture("asset-name")` for covers and the banner; `WrappingRow { … }` for stats; `SmallCard(badge: CardBadge(systemImage:isOn:)?, …)`; and the modifiers `.screenBackground()`, `.purpleBand()`, `.sectionTitle()`, `.pushedScreenTitle(_:)`. `TabHeader`, `.purpleBand()` and `EmptyMessage` add the side margin themselves.

Added before wave 4, also by chunk 3, because Workouts, Routines, Search and Favorites show the same cards:

```swift
struct WorkoutCard: View { init(item: WorkoutItem, calories: Int, isFavorite: Bool?, onOpen: @escaping () -> Void, onToggleFavorite: (() -> Void)?) }   // no star for a routine
struct ExerciseCard: View { init(exercise: Exercise, calories: Int, isFavorite: Bool, onOpen: @escaping () -> Void, onToggleFavorite: @escaping () -> Void) }
```

### 3.4 Navigation (chunk 4)

```swift
enum AppTab: String, CaseIterable { case home, workouts, routines, log }
@Observable final class TabCoordinator { var selected: AppTab; func coordinator(for: AppTab) -> AppCoordinator }
// AppCoordinator.ScreenId: home, workouts, routines, log, workout, exercise, search, favorites, profile, editProfile, createRoutine
// RoutineFlowCoordinator.ScreenId: pickExercises, nameRoutine. Events: finished, cancelled
@Observable final class RoutineDraft { var exerciseIDs: [Int]; var name: String }
```

ViewModel events: `openWorkout(WorkoutItem)`, `openExercise(Exercise)`, `openSearch`, `openProfile`, `openFavorites`, `openEditProfile`, `openWorkoutsTab`, `createRoutine`, `next`, `finished`, `cancelled`. Each screen has only those it needs. Chunk 4 creates every screen's two files with its final events and initializer and an empty body. Later chunks fill them in.

### 3.5 Accessibility identifiers

`tab.<tab>`, `header.search`, `header.profile`, `workout.<id>`, `exercise.<number>`, `star.workout.<id>`, `star.exercise.<number>`, `workout.finish`, `workout.saved`, `routine.create`, `routine.card.<name>`, `routine.delete.<name>`, `flow.next`, `flow.save`, `flow.cancel`, `flow.name`, `search.field`, `filter.<value>`, `log.entry`, `log.previous`, `log.next`, `log.day.<n>`, `profile.edit`, `profile.favorites`, `edit.name`, `edit.weight`, `edit.save`. A star's accessibility value is "Favorite" or "Not favorite".

## 4. Chunks

Paths are inside `BJJDrillSergeant/`. Each chunk also owns one unit test file named after it.

| # | Builds | Requirements | Files it owns | Wave | Model | Effort | Status |
|---|---|---|---|---|---|---|---|
| 1 | Project setup, device settings, icon, images; removes unused template parts | R1.2–R1.4, R2.6 | everything copied, `Assets.xcassets` | 1 | Sonnet | medium | done |
| 2 | Models, content, calories, saving, data store | R2.1–R2.4, R2.7–R2.9, R8.2, R9.5, R11.1, R12.5, R13 | `Models/`, `Services/`, `AppRoot/InjectableContainer+*` | 2 | Opus | medium | done |
| 3 | Colors and shared views | R2.4, R2.5, R11.1, R14.3–R14.8 | `ViewsAndViewModels/Shared/` | 2 | Opus | medium | done |
| 4 | Tabs, coordinators, create flow's coordinator, empty screens | R3, R4.2, R8.3 | `Coordinator/`, `AppRoot/MainApp.swift`, container files, all screen folders | 3 | Opus | high | done |
| 5 | Home, Workouts, Workout and Exercise screens | R4–R7 | those four folders | 4 | Sonnet | high | done |
| 6 | Routines and the two create steps | R8 | `Routines/`, `PickExercises/`, `NameRoutine/` | 4 | Sonnet | medium | done |
| 7 | Log with calendar | R9 | `Log/` | 4 | Sonnet | high | done |
| 8 | Search, Favorites, Profile, Edit profile | R10–R12 | those four folders | 4 | Sonnet | high | done |
| 9 | UI tests | R15.2 | `UI Tests/` | 5 | Sonnet | high | done |
| 10 | App README | R15.4 | `README.md` | 5 | Haiku | low | done |

**Simulators:** workers use iPhone 17 (`6B73F038`), iPhone 17e (`CDCAD691`) and iPhone Air (`85D8E327`) on iOS 27.0, and iPhone 17 (`869D63DE`) on iOS 26.2. The final check uses iPhone 17 Pro (`3DB2081A`) on iOS 26.2. The iPhone 18 Pro that was already running is left alone.

## 5. Coverage

U = unit test, I = UI test, S = screenshot, C = reading the code or settings.

| Requirement | Chunk | Check |
|---|---|---|
| R1.1 | all | S |
| R1.2, R1.3, R1.4 | 1 | C |
| R2.1, R2.2, R2.3 | 2 | U |
| R2.4 | 2, 3 | U, S of all 18 pictures |
| R2.5 | 3 | S, C |
| R2.6 | 1 | S |
| R2.7, R2.8, R2.9 | 2 | U |
| R3.1, R3.2, R3.3, R3.4 | 4 | U, I, S |
| R4.1, R4.2, R4.3 | 5, 4 | U, I, S |
| R5.1, R5.2 | 5 | U, I, S |
| R6.1, R6.2, R6.3 | 5 | U, I, S |
| R7.1 | 5 | U, S |
| R7.2 | 5 | U with a fake opener; by hand in the simulator |
| R8.1, R8.2, R8.3, R8.4, R8.5 | 6, 4 | U, I, S |
| R9.1, R9.2, R9.3, R9.4 | 7 | U, S |
| R9.5 | 2 | U |
| R10.1 | 8 | I, S |
| R10.2, R10.3, R10.4 | 8 | U |
| R10.5 | 8 | I |
| R11.1 | 2, 3 | U, I |
| R11.2 | 5, 8 | S |
| R11.3 | 8 | U, I |
| R12.1, R12.2, R12.3, R12.4 | 8 | U, I, S |
| R12.5 | 8 | C |
| R13.1 | 2 | U, I (relaunch) |
| R13.2 | 2 | U |
| R13.3 | 2 | C |
| R14.1, R14.2 | 3, 5–8 | S beside each frame |
| R14.3, R14.4, R14.6, R14.7 | 3, 4, 6 | S, C |
| R14.5 | 3, 5–8 | S at the largest non-accessibility size |
| R14.8 | all screens | I, C |
| R15.1 | 2–8 | test results |
| R15.2 | 9 | test results |
| R15.3 | orchestrator | clean build and full test run, Release build |
| R15.4 | 10 | C |
