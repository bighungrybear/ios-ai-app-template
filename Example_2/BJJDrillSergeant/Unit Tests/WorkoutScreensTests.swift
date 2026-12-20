//
//  WorkoutScreensTests.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// Home, Workouts, Workout and Exercise: what their view models show and do.

import Combine
import Foundation
import Testing
@testable import BJJDrillSergeant

@MainActor
@Suite(.serialized)
struct WorkoutScreensTests {
    
    private typealias Screen = AppCoordinator.ScreenId
    
    private let clock = FakeClock()
    private let opener = FakeVideoOpener()
    private let store: AppDataStore
    private let container: InjectableContainer
    
    init() {
        store = makeStore(clock: clock)
        container = InjectableContainer()
        container.store(store)
        container.store(clock.clock)
        container.store(opener as VideoOpenerProtocol)
    }
    
    private func workoutModel(_ item: WorkoutItem) -> WorkoutViewModel<Screen> {
        WorkoutViewModel(screenId: .workout, item: item)
    }
    
    private func routine(_ ids: [Int]) -> WorkoutItem {
        .routine(Routine(id: UUID(), name: "Monday", exerciseIDs: ids, createdAt: clock.now))
    }
    
    // MARK: - Home
    
    @Test func homeGreetsByNameOrWithTheAppName() {
        InjectableContainer.withContainer(container) {
            let home = HomeViewModel(screenId: Screen.home)
            #expect(home.title == "BJJ Drill Sergeant")
            #expect(home.subtitle == "Drill. Sweat. Repeat.")
            store.saveProfile(Profile(name: "Madison"))
            #expect(home.title == "Hi, Madison")
            store.saveProfile(Profile(name: "  "))
            #expect(home.title == "BJJ Drill Sergeant")
        }
    }
    
    @Test func homeRecommendsOneWorkoutPerLevel() {
        InjectableContainer.withContainer(container) {
            let home = HomeViewModel(screenId: Screen.home)
            #expect(home.recommended.map(\.id) == ["mat-basics", "scramble-flow", "fight-pace"])
            #expect(home.recommended.map(\.level) == [.beginner, .intermediate, .advanced])
            #expect(home.recommended.map { home.minutes(for: $0) } == [15, 15, 20])
            #expect(home.recommended.map { home.calories(for: $0) } == [95, 95, 235])
        }
    }
    
    @Test func caloriesFollowTheProfilesWeight() {
        InjectableContainer.withContainer(container) {
            let home = HomeViewModel(screenId: Screen.home)
            let workouts = WorkoutsViewModel(screenId: Screen.workouts)
            let matBasics = home.recommended[0]
            #expect(home.calories(for: matBasics) == 95)
            store.saveProfile(Profile(weightKg: 100))
            #expect(home.calories(for: matBasics) == 125)
            #expect(workouts.calories(for: matBasics) == 125)
            #expect(workoutModel(.builtIn(matBasics)).caloriesText == "125 kcal")
            store.saveProfile(Profile(weightKg: 60))
            #expect(home.calories(for: matBasics) == 75)
        }
    }
    
    // MARK: - Workouts
    
    @Test func workoutsFilterByLevelStartingWithBeginner() {
        InjectableContainer.withContainer(container) {
            let workouts = WorkoutsViewModel(screenId: Screen.workouts)
            #expect(workouts.levels.map(\.1) == ["Beginner", "Intermediate", "Advanced"])
            #expect(workouts.level == .beginner)
            #expect(workouts.workouts.map(\.id) == ["mat-basics", "rolling-basics"])
            workouts.level = .intermediate
            #expect(workouts.workouts.map(\.id) == ["scramble-flow", "pass-and-defend"])
            workouts.level = .advanced
            #expect(workouts.workouts.map(\.id) == ["inversion-and-grip", "fight-pace"])
        }
    }
    
    @Test func aStarChangesEverywhereAtOnce() {
        InjectableContainer.withContainer(container) {
            let home = HomeViewModel(screenId: Screen.home)
            let workouts = WorkoutsViewModel(screenId: Screen.workouts)
            let matBasics = home.recommended[0]
            let screen = workoutModel(.builtIn(matBasics))
            #expect(!home.isFavorite(matBasics))
            #expect(screen.isFavorite == false)
            
            home.toggleFavorite(matBasics)
            #expect(workouts.isFavorite(matBasics))
            #expect(screen.isFavorite == true)
            #expect(store.favorites == [.workout("mat-basics")])
            
            screen.toggleFavorite()
            #expect(!home.isFavorite(matBasics))
            #expect(store.favorites.isEmpty)
        }
    }
    
    @Test func anExerciseStarTogglesOnlyThatExercise() {
        InjectableContainer.withContainer(container) {
            let exercise = ExerciseViewModel(screenId: Screen.exercise, exercise: Catalog.exercises[1])
            exercise.toggleFavorite()
            #expect(exercise.isFavorite)
            #expect(store.favorites == [.exercise(2)])
            exercise.toggleFavorite()
            #expect(!exercise.isFavorite)
            #expect(store.favorites.isEmpty)
        }
    }
    
    // MARK: - Workout screen
    
    @Test func aBuiltInWorkoutShowsItsDetails() throws {
        try InjectableContainer.withContainer(container) {
            let screen = workoutModel(try builtIn("pass-and-defend"))
            #expect(screen.name == "Pass and Defend")
            #expect(screen.levelTitle == "Intermediate")
            #expect(screen.summary == "Guard passing speed, takedown defense and strength.")
            #expect(screen.coverImageName == "pass-and-defend")
            #expect(screen.starID == "star.workout.pass-and-defend")
            #expect(screen.minutesText == "19 min")
            #expect(screen.caloriesText == "170 kcal")
            #expect(screen.exercises.map(\.id) == [10, 11, 12])
        }
    }
    
    @Test func aRoutineHasNoLevelSummaryOrStarAndUsesTheFirstPicture() {
        InjectableContainer.withContainer(container) {
            let screen = workoutModel(routine([8, 11]))
            #expect(screen.name == "Monday")
            #expect(screen.levelTitle == nil)
            #expect(screen.summary == nil)
            #expect(screen.coverImageName == nil)
            #expect(screen.starID == nil)
            #expect(screen.isFavorite == nil)
            #expect(screen.firstExercise?.id == 8)
            #expect(screen.exercises.map(\.id) == [8, 11])
            #expect(screen.minutesText == "10 min")
            
            screen.toggleFavorite()
            #expect(store.favorites.isEmpty)
        }
    }
    
    @Test func theExercisesOpenInOrderWithACombinedLabel() throws {
        try InjectableContainer.withContainer(container) {
            let screen = workoutModel(try builtIn("mat-basics"))
            var opened: [Exercise] = []
            screen.eventSubject.sink { event in
                if case .openExercise(let exercise) = event { opened.append(exercise) }
            }.store(in: &screen.cancellables)
            #expect(screen.exercises.map(\.name) == ["Shrimping (Hip Escape)", "Bridge (Upa)", "Technical Stand-Up"])
            #expect(screen.rowLabel(screen.exercises[1]) == "Bridge (Upa), 10 reps per side, 5 min")
            screen.openExercise(screen.exercises[1])
            #expect(opened.map(\.id) == [2])
        }
    }
    
    // MARK: - Finishing
    
    @Test func finishingLogsTheNameMinutesCaloriesAndTime() throws {
        try InjectableContainer.withContainer(container) {
            store.saveProfile(Profile(weightKg: 100))
            let screen = workoutModel(try builtIn("mat-basics"))
            screen.finish()
            let entry = try #require(store.log.first)
            #expect(store.log.count == 1)
            #expect(entry.name == "Mat Basics")
            #expect(entry.minutes == 15)
            #expect(entry.calories == 125)
            #expect(entry.finishedAt == clock.now)
            #expect(screen.isSavedShown)
        }
    }
    
    @Test func aQuickSecondTapCountsOnce() throws {
        try InjectableContainer.withContainer(container) {
            let screen = workoutModel(try builtIn("mat-basics"))
            let start = clock.now
            screen.finish()
            screen.finish()
            clock.now = start.addingTimeInterval(0.9)
            screen.finish()
            #expect(store.log.count == 1)
            #expect(store.log.first?.name == "Mat Basics")
            #expect(store.log.first?.finishedAt == start)
        }
    }
    
    @Test func aTapAfterOneSecondCountsAgain() throws {
        try InjectableContainer.withContainer(container) {
            let screen = workoutModel(try builtIn("mat-basics"))
            let start = clock.now
            screen.finish()
            clock.now = start.addingTimeInterval(1)
            screen.finish()
            #expect(store.log.count == 2)
            
            // The second second is counted from the last counted tap, not from the ignored one
            clock.now = start.addingTimeInterval(1.5)
            screen.finish()
            #expect(store.log.count == 2)
            clock.now = start.addingTimeInterval(2)
            screen.finish()
            #expect(store.log.count == 3)
            #expect(store.log.map(\.finishedAt) == [2, 1, 0].map { start.addingTimeInterval($0) })
        }
    }
    
    @Test func aClockMovedBackDoesNotBlockTheTap() throws {
        try InjectableContainer.withContainer(container) {
            let screen = workoutModel(try builtIn("mat-basics"))
            screen.finish()
            clock.now = clock.now.addingTimeInterval(-3600)
            screen.finish()
            #expect(store.log.count == 2)
            // And the new time is the one the next tap is measured from
            clock.now = clock.now.addingTimeInterval(0.5)
            screen.finish()
            #expect(store.log.count == 2)
        }
    }
    
    @Test func theSavedMessageShowsAgainAndThenHides() async throws {
        try await InjectableContainer.withContainer(container) {
            let screen = workoutModel(try builtIn("mat-basics"))
            #expect(!screen.isSavedShown)
            screen.finish()
            #expect(screen.isSavedShown)
            try await Task.sleep(for: .seconds(2))
            clock.now = clock.now.addingTimeInterval(2)
            screen.finish()
            try await Task.sleep(for: .seconds(2))
            // The second tap started the three seconds again
            #expect(screen.isSavedShown)
            try await Task.sleep(for: .seconds(1.5))
            #expect(!screen.isSavedShown)
        }
    }
    
    // MARK: - Exercise screen
    
    @Test func openingTheVideoPassesTheYouTubeLink() {
        InjectableContainer.withContainer(container) {
            let bridge = ExerciseViewModel(screenId: Screen.exercise, exercise: Catalog.exercises[1])
            bridge.openVideo()
            let berimbolo = ExerciseViewModel(screenId: Screen.exercise, exercise: Catalog.exercises[13])
            berimbolo.openVideo()
            #expect(opener.opened.map(\.absoluteString) == [
                "https://www.youtube.com/watch?v=d7ZQzwka_6I",
                "https://www.youtube.com/watch?v=Y6463Y4-S_A",
            ])
        }
    }
    
    @Test func anExerciseShowsItsMinutesAndCalories() {
        InjectableContainer.withContainer(container) {
            let sprawl = ExerciseViewModel(screenId: Screen.exercise, exercise: Catalog.exercises[10])
            #expect(sprawl.minutesText == "5 min")
            #expect(sprawl.caloriesText == "50 kcal")
            store.saveProfile(Profile(weightKg: 150))
            #expect(sprawl.caloriesText == "100 kcal")
        }
    }
}
