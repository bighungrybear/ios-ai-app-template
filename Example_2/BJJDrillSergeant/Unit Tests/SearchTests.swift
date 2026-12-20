//
//  SearchTests.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Combine
import Foundation
import Testing
@testable import BJJDrillSergeant

// MARK: - Search rules

struct SearchRulesTests {
    
    private func routine(_ name: String, exerciseIDs: [Int] = [1], at seconds: TimeInterval = 0) -> Routine {
        Routine(id: UUID(), name: name, exerciseIDs: exerciseIDs, createdAt: Date(timeIntervalSince1970: seconds))
    }
    
    private func ids(_ items: [ListedItem]) -> [String] {
        items.map(\.id)
    }
    
    private func search(
        _ query: String, _ filter: ItemFilter = .all, routines: [Routine] = []
    ) -> [ListedItem] {
        SearchRules.results(for: query, filter: filter, routines: routines)
    }
    
    @Test func nothingTypedShowsEverythingInOrder() {
        let routines = [routine("New", at: 2), routine("Old", at: 1)]
        let expected = Catalog.workouts.map { "workout.\($0.id)" }
            + routines.map { "routine.\($0.id)" }
            + Catalog.exercises.map { "exercise.\($0.id)" }
        #expect(ids(search("", routines: routines)) == expected)
        #expect(ids(search("   \n ", routines: routines)) == expected)
    }
    
    @Test func theFilterKeepsOnlyItsKind() {
        let routines = [routine("Mine")]
        let workouts = search("", .workouts, routines: routines)
        #expect(workouts.count == 7)
        #expect(workouts.allSatisfy { if case .workout = $0 { true } else { false } })
        let exercises = search("", .exercises, routines: routines)
        #expect(exercises.count == 18)
        #expect(exercises.allSatisfy { if case .exercise = $0 { true } else { false } })
        #expect(search("mine", .exercises, routines: routines).isEmpty)
        #expect(ids(search("mine", .workouts, routines: routines)).count == 1)
    }
    
    @Test func aWordIsFoundInsideAWord() {
        #expect(ids(search("shrimp", .exercises)) == ["exercise.1"])
        #expect(ids(search("RIMPIN", .exercises)) == ["exercise.1"])
    }
    
    @Test func caseAndAccentsMakeNoDifference() {
        #expect(ids(search("SPRÁWL", .exercises)) == ids(search("sprawl", .exercises)))
        #expect(ids(search("sprawl", .exercises)).contains("exercise.11"))
        let accented = [routine("Café Routine")]
        #expect(search("cafe", routines: accented).count == 1)
        #expect(search("CAFÉ", routines: accented).count == 1)
    }
    
    @Test func everyWordMustBeFoundInAnyOrder() {
        #expect(ids(search("hips push", .exercises)) == ["exercise.1"])
        #expect(ids(search("push hips", .exercises)) == ["exercise.1"])
        #expect(search("hips zebra", .exercises).isEmpty)
    }
    
    @Test func wordsMayBeSpreadOverNameAndSummary() {
        // "Mat Basics": the name has "mat", the summary has "escape"
        #expect(ids(search("mat escape", .workouts)) == ["workout.mat-basics"])
        // Exercise 1: name has "shrimping", description has "hips"
        #expect(ids(search("shrimping hips", .exercises)) == ["exercise.1"])
    }
    
    @Test func extraWhiteSpaceBetweenWordsIsIgnored() {
        #expect(ids(search("  mat \t  escape  ", .workouts)) == ["workout.mat-basics"])
    }
    
    @Test func routinesAreFoundOnlyByName() {
        // The words are in the exercise's name, but a routine has only its own name
        let routines = [routine("Morning", exerciseIDs: [1])]
        #expect(search("shrimping", .workouts, routines: routines).isEmpty)
        #expect(ids(search("morn", .workouts, routines: routines)) == ["routine.\(routines[0].id)"])
    }
    
    @Test func aNameMatchInAnExerciseComesBeforeASummaryMatchInAWorkout() {
        // "sit" is in the name of exercise 8 and in the summary of Scramble Flow (and the descriptions of 4 and 6)
        #expect(ids(search("sit")) == ["exercise.8", "workout.scramble-flow", "exercise.4", "exercise.6"])
    }
    
    @Test func eachGroupKeepsWorkoutsThenRoutinesThenExercises() {
        // "roll": the name of Rolling Basics and of exercises 4, 5 and 7; the description of 14
        #expect(ids(search("roll")) == [
            "workout.rolling-basics", "exercise.4", "exercise.5", "exercise.7", "exercise.14",
        ])
        let routines = [routine("Roll call")]
        #expect(ids(search("roll", routines: routines)) == [
            "workout.rolling-basics", "routine.\(routines[0].id)", "exercise.4", "exercise.5", "exercise.7", "exercise.14",
        ])
        // A routine is always a name match, so it comes before the summary matches
        let sitUp = [routine("Sit up")]
        #expect(ids(search("sit", routines: sitUp)) == [
            "routine.\(sitUp[0].id)", "exercise.8", "workout.scramble-flow", "exercise.4", "exercise.6",
        ])
    }
    
    @Test func nameMatchesWithSeveralWordsNeedEveryWordInTheName() {
        // Both words are in the name of "Inversion and Grip" and not in the name of exercise 15 (Towel Pull-Up)
        #expect(ids(search("grip inversion")) == ["workout.inversion-and-grip"])
        // "grip" alone: the name of the workout, then the description of exercise 15
        #expect(ids(search("grip")) == ["workout.inversion-and-grip", "exercise.15"])
    }
    
    @Test func nothingFoundGivesAnEmptyList() {
        #expect(search("xyzzy").isEmpty)
    }
    
    @Test func routinesComeNewestFirst() {
        let routines = [routine("Zeta B", at: 2), routine("Zeta A", at: 1)]
        let results = ids(search("zeta", routines: routines))
        #expect(results == routines.map { "routine.\($0.id)" })
    }
}

// MARK: - Search screen model

@MainActor
struct SearchViewModelTests {
    
    private typealias Model = SearchViewModel<AppCoordinator.ScreenId>
    
    @Test func resultsFollowTheTextAndTheFilter() {
        let container = InjectableContainer.makePreview()
        InjectableContainer.withContainer(container) {
            let model = Model(screenId: .search)
            #expect(model.results.count == 6 + 18)
            model.query = "sprawl"
            #expect(model.results.first?.id == "exercise.11")
            model.filter = .workouts
            #expect(model.results.allSatisfy { $0.id.hasPrefix("workout.") })
            model.query = "zzz"
            #expect(model.results.isEmpty)
        }
    }
    
    @Test func theStoresRoutinesAreSearchedAndHaveNoStar() throws {
        let container = InjectableContainer.makePreview()
        let store = container.resolve(AppDataStore.self)
        try InjectableContainer.withContainer(container) {
            store.addRoutine(name: "Evening drills", exerciseIDs: [1])
            let model = Model(screenId: .search)
            model.query = "evening"
            let item = try #require(model.results.first)
            #expect(model.results.count == 1)
            #expect(model.isFavorite(item) == nil)
            model.toggleFavorite(item)
            #expect(store.favorites.isEmpty)
        }
    }
    
    @Test func starsChangeTheStoreAndOpeningSendsTheEvents() throws {
        let container = InjectableContainer.makePreview()
        let store = container.resolve(AppDataStore.self)
        try InjectableContainer.withContainer(container) {
            let model = Model(screenId: .search)
            model.query = "sprawl"
            let exercise = try #require(model.results.first)
            #expect(model.isFavorite(exercise) == false)
            model.toggleFavorite(exercise)
            #expect(model.isFavorite(exercise) == true)
            #expect(store.favorites == [.exercise(11)])
            
            var events: [String] = []
            let cancellable = model.eventSubject.sink { event in
                switch event {
                case .openWorkout(let item): events.append("workout \(item.name)")
                case .openExercise(let exercise): events.append("exercise \(exercise.name)")
                }
            }
            model.open(exercise)
            model.query = "mat basics"
            model.open(try #require(model.results.first))
            #expect(events == ["exercise Sprawl", "workout Mat Basics"])
            cancellable.cancel()
        }
    }
    
    @Test func caloriesFollowTheProfileWeight() throws {
        let container = InjectableContainer.makePreview()
        let store = container.resolve(AppDataStore.self)
        try InjectableContainer.withContainer(container) {
            let model = Model(screenId: .search)
            model.query = "mat basics"
            let item = try #require(model.results.first)
            #expect(model.calories(for: item) == 95)
            store.saveProfile(Profile(name: "", weightKg: 100))
            #expect(model.calories(for: item) == 125)
        }
    }
}

// MARK: - Favorites

@MainActor
struct FavoritesViewModelTests {
    
    private typealias Model = FavoritesViewModel<AppCoordinator.ScreenId>
    
    private func withFavorites(
        _ favorites: [Favorite], perform body: (Model, AppDataStore) throws -> Void
    ) rethrows {
        let container = InjectableContainer.makePreview()
        let store = container.resolve(AppDataStore.self)
        // The store lists the last added first
        for favorite in favorites.reversed() { store.toggleFavorite(favorite) }
        try InjectableContainer.withContainer(container) {
            try body(Model(screenId: .favorites), store)
        }
    }
    
    @Test func theLastAddedComesFirst() {
        withFavorites([.exercise(3), .workout("mat-basics"), .exercise(11)]) { model, _ in
            #expect(model.items.map(\.id) == ["exercise.3", "workout.mat-basics", "exercise.11"])
        }
    }
    
    @Test func theFilterKeepsOneKindInTheSameOrder() {
        withFavorites([.exercise(3), .workout("mat-basics"), .exercise(11), .workout("fight-pace")]) { model, _ in
            model.filter = .workouts
            #expect(model.items.map(\.id) == ["workout.mat-basics", "workout.fight-pace"])
            model.filter = .exercises
            #expect(model.items.map(\.id) == ["exercise.3", "exercise.11"])
            model.filter = .all
            #expect(model.items.count == 4)
        }
    }
    
    @Test func idsThatNoLongerExistAreSkipped() {
        withFavorites([.exercise(99), .workout("gone"), .exercise(2)]) { model, _ in
            #expect(model.items.map(\.id) == ["exercise.2"])
        }
    }
    
    @Test func anEmptyFilterHasAMessage() {
        withFavorites([.exercise(1)]) { model, _ in
            #expect(model.emptyMessage == "No favorites yet. Tap a star to add one.")
            model.filter = .workouts
            #expect(model.items.isEmpty)
            #expect(model.emptyMessage == "No favorite workouts yet.")
            model.filter = .exercises
            #expect(model.items.count == 1)
            #expect(model.emptyMessage == "No favorite exercises yet.")
        }
    }
    
    @Test func removingAStarRemovesTheRowAtOnce() throws {
        try withFavorites([.exercise(3), .workout("mat-basics")]) { model, store in
            let item = try #require(model.items.first)
            #expect(model.isFavorite(item) == true)
            model.toggleFavorite(item)
            #expect(model.items.map(\.id) == ["workout.mat-basics"])
            #expect(store.favorites == [.workout("mat-basics")])
        }
    }
    
    @Test func openingSendsTheEvents() {
        withFavorites([.exercise(3), .workout("mat-basics")]) { model, _ in
            var events: [String] = []
            let cancellable = model.eventSubject.sink { event in
                switch event {
                case .openWorkout(let item): events.append(item.name)
                case .openExercise(let exercise): events.append(exercise.name)
                }
            }
            for item in model.items { model.open(item) }
            #expect(events == ["Technical Stand-Up", "Mat Basics"])
            cancellable.cancel()
        }
    }
}
