//
//  AppDataStoreTests.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation
import Testing
@testable import BJJDrillSergeant

@MainActor
struct AppDataStoreTests {
    
    private let storage = InMemoryStorageService()
    private let clock = FakeClock()
    private let store: AppDataStore
    
    init() {
        store = makeStore(storage: storage, clock: clock)
    }
    
    @Test func startsEmpty() {
        #expect(store.routines.isEmpty)
        #expect(store.log.isEmpty)
        #expect(store.favorites.isEmpty)
        #expect(store.profile == Profile())
    }
    
    // MARK: - Routines
    
    @Test func newRoutinesComeFirstWithACleanName() {
        store.addRoutine(name: "First", exerciseIDs: [3, 1])
        store.addRoutine(name: "  Second ", exerciseIDs: [2])
        #expect(store.routines.map(\.name) == ["Second", "First"])
        #expect(store.routines.last?.exerciseIDs == [3, 1])
        #expect(store.routines.first?.createdAt == clock.now)
    }
    
    @Test func aRoutineNeedsANameAndAnExercise() {
        store.addRoutine(name: "   ", exerciseIDs: [1])
        store.addRoutine(name: "Empty", exerciseIDs: [])
        #expect(store.routines.isEmpty)
    }
    
    @Test func deletingARoutineKeepsItsLogEntries() throws {
        store.addRoutine(name: "Keep", exerciseIDs: [1])
        store.addRoutine(name: "Delete", exerciseIDs: [2])
        let routine = try #require(store.routines.first)
        store.logFinished(.routine(routine))
        store.deleteRoutine(id: routine.id)
        #expect(store.routines.map(\.name) == ["Keep"])
        #expect(store.log.map(\.name) == ["Delete"])
    }
    
    // MARK: - Log
    
    @Test func finishedWorkoutsAreLoggedNewestFirst() throws {
        let start = clock.now
        store.logFinished(try builtIn("mat-basics"))
        clock.now += 60
        store.logFinished(try builtIn("fight-pace"))
        #expect(store.log.map(\.name) == ["Fight Pace", "Mat Basics"])
        #expect(store.log.map(\.minutes) == [20, 15])
        #expect(store.log.map(\.calories) == [235, 95])
        #expect(store.log.map(\.finishedAt) == [start + 60, start])
    }
    
    @Test func aNewWeightChangesCaloriesButNotTheLog() throws {
        let matBasics = try builtIn("mat-basics")
        store.logFinished(matBasics)
        store.saveProfile(Profile(name: "", weightKg: 150))
        #expect(store.calories(matBasics.exercises) == 190)
        #expect(store.log.map(\.calories) == [95])
        store.logFinished(matBasics)
        #expect(store.log.map(\.calories) == [190, 95])
    }
    
    // MARK: - Favorites and profile
    
    @Test func favoritesAreLastAddedFirst() {
        store.toggleFavorite(.exercise(3))
        store.toggleFavorite(.workout("mat-basics"))
        #expect(store.favorites == [.workout("mat-basics"), .exercise(3)])
        store.toggleFavorite(.exercise(3))
        #expect(store.favorites == [.workout("mat-basics")])
        #expect(!store.isFavorite(.exercise(3)))
        store.toggleFavorite(.exercise(3))
        #expect(store.favorites == [.exercise(3), .workout("mat-basics")])
        #expect(store.isFavorite(.exercise(3)))
    }
    
    @Test func savingTheProfileCleansTheName() {
        store.saveProfile(Profile(name: " Chan ", weightKg: 80.5))
        #expect(store.profile == Profile(name: "Chan", weightKg: 80.5))
        store.saveProfile(Profile(name: " ", weightKg: nil))
        #expect(store.profile == Profile())
    }
}
