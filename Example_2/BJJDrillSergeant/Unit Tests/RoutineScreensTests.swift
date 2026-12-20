//
//  RoutineScreensTests.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Combine
import Foundation
import Testing
@testable import BJJDrillSergeant

@MainActor
@Suite(.serialized)
struct RoutineScreensTests {
    
    private typealias Screen = AppCoordinator.ScreenId
    private typealias FlowScreen = RoutineFlowCoordinator<Screen>.ScreenId
    
    private let clock = FakeClock()
    private let store: AppDataStore
    private let container = InjectableContainer()
    
    init() {
        store = makeStore(clock: clock)
        container.store(store)
    }
    
    private func routines() -> RoutinesViewModel<Screen> {
        RoutinesViewModel(screenId: .routines)
    }
    
    private func pick() -> PickExercisesViewModel<FlowScreen> {
        PickExercisesViewModel(screenId: .pickExercises, draft: RoutineDraft())
    }
    
    private func name(_ draft: RoutineDraft) -> NameRoutineViewModel<FlowScreen> {
        NameRoutineViewModel(screenId: .nameRoutine, draft: draft)
    }
    
    // MARK: - Routines list
    
    @Test func listsRoutinesNewestFirstWithTheirValues() {
        InjectableContainer.withContainer(container) {
            store.addRoutine(name: "Old", exerciseIDs: [1])
            store.addRoutine(name: "New", exerciseIDs: [2, 3])
            let model = routines()
            #expect(model.routines.map(\.name) == ["New", "Old"])
            let routine = model.routines[0]
            #expect(routine.exercises.count == 2)
            #expect(WorkoutItem.routine(routine).minutes == Catalog.exercises[1].minutes + Catalog.exercises[2].minutes)
            #expect(model.calories(for: routine) == store.calories(routine.exercises))
        }
    }
    
    @Test func startsEmpty() {
        InjectableContainer.withContainer(container) {
            #expect(routines().routines.isEmpty)
        }
    }
    
    @Test func deletingOneOfTwoWithTheSameNameRemovesOnlyThatOne() {
        InjectableContainer.withContainer(container) {
            store.addRoutine(name: "Same", exerciseIDs: [1])
            store.addRoutine(name: "Same", exerciseIDs: [2])
            let model = routines()
            let newest = model.routines[0]
            let oldest = model.routines[1]
            model.askToDelete(oldest)
            #expect(model.isAskingToDelete)
            model.confirmDelete(oldest)
            #expect(model.routines.map(\.id) == [newest.id])
            #expect(!model.isAskingToDelete)
        }
    }
    
    @Test func deletingWorksEvenIfTheAlertClosedFirst() {
        InjectableContainer.withContainer(container) {
            store.addRoutine(name: "Same", exerciseIDs: [1])
            store.addRoutine(name: "Same", exerciseIDs: [2])
            let model = routines()
            let oldest = model.routines[1]
            model.askToDelete(oldest)
            model.isAskingToDelete = false
            #expect(model.routineToDelete == oldest)
            model.confirmDelete(oldest)
            #expect(model.routines.count == 1)
            #expect(model.routines[0].id != oldest.id)
        }
    }
    
    @Test func cancellingADeletionKeepsEverything() {
        InjectableContainer.withContainer(container) {
            store.addRoutine(name: "Keep", exerciseIDs: [1])
            let model = routines()
            model.askToDelete(model.routines[0])
            model.cancelDelete()
            #expect(model.routines.count == 1)
            #expect(!model.isAskingToDelete)
        }
    }
    
    @Test func logEntriesStayAfterADeletion() {
        InjectableContainer.withContainer(container) {
            store.addRoutine(name: "Gone", exerciseIDs: [1, 2])
            let model = routines()
            store.logFinished(.routine(model.routines[0]))
            model.askToDelete(model.routines[0])
            model.confirmDelete(model.routines[0])
            #expect(model.routines.isEmpty)
            #expect(store.log.map(\.name) == ["Gone"])
        }
    }
    
    // MARK: - Step 1
    
    @Test func groupsAllExercisesByLevelInCatalogOrder() {
        let groups = pick().groups
        #expect(groups.map(\.level) == [.beginner, .intermediate, .advanced])
        #expect(groups.map(\.exercises.count) == [6, 6, 6])
        #expect(groups[0].exercises.map(\.id) == [1, 2, 3, 4, 5, 6])
        #expect(groups[1].exercises.map(\.id) == [7, 8, 9, 10, 11, 12])
        #expect(groups[2].exercises.map(\.id) == [13, 14, 15, 16, 17, 18])
    }
    
    @Test func tapOrderIsTheOrderAndRemovingMovesTheOthersUp() {
        let model = pick()
        let (a, b, c) = (Catalog.exercises[10], Catalog.exercises[1], Catalog.exercises[16])
        model.toggle(a)
        model.toggle(b)
        model.toggle(c)
        #expect(model.draft.exerciseIDs == [11, 2, 17])
        #expect(model.position(of: b) == 2)
        #expect(model.accessibilityValue(for: b) == "Picked, number 2")
        
        model.toggle(a)
        #expect(model.position(of: a) == nil)
        #expect(model.accessibilityValue(for: a) == "Not picked")
        #expect(model.position(of: b) == 1)
        #expect(model.position(of: c) == 2)
    }
    
    @Test func nextNeedsOnePickedExercise() {
        let model = pick()
        var events: [PickExercisesViewModel<FlowScreen>.Event] = []
        let subscription = model.eventSubject.sink { events.append($0) }
        model.goOn()
        #expect(events.isEmpty)
        model.toggle(Catalog.exercises[0])
        model.goOn()
        #expect(events.count == 1)
        subscription.cancel()
    }
    
    // MARK: - Step 2
    
    @Test func saveNeedsANameWithMoreThanSpaces() {
        let draft = RoutineDraft()
        draft.toggle(1)
        draft.name = "   "
        #expect(!draft.canSave)
        draft.name = " A "
        #expect(draft.canSave)
    }
    
    @Test func savingTrimsTheNameAndListsExercisesInOrder() {
        InjectableContainer.withContainer(container) {
            let draft = RoutineDraft()
            draft.toggle(5)
            draft.toggle(2)
            draft.name = "  Warm-up  "
            let model = name(draft)
            #expect(model.exercises.map(\.id) == [5, 2])
            #expect(model.totalMinutes == Catalog.exercises[4].minutes + Catalog.exercises[1].minutes)
            #expect(model.totalCalories == store.calories(model.exercises))
            model.save()
            #expect(store.routines.first?.name == "Warm-up")
            #expect(store.routines.first?.exerciseIDs == [5, 2])
        }
    }
    
    @Test func spacesOnlyCannotBeSaved() {
        InjectableContainer.withContainer(container) {
            let draft = RoutineDraft()
            draft.toggle(1)
            draft.name = "   "
            name(draft).save()
            #expect(store.routines.isEmpty)
        }
    }
    
    @Test func nameIsLimitedToFortyCharacters() {
        let draft = RoutineDraft()
        let model = name(draft)
        
        draft.name = String(repeating: "a", count: 40)
        model.limitName()
        #expect(draft.name.count == 40)
        
        draft.name = String(repeating: "a", count: 41)
        model.limitName()
        #expect(draft.name == String(repeating: "a", count: 40))
        
        // Pasted text
        draft.name = String(repeating: "word ", count: 30)
        model.limitName()
        #expect(draft.name.count == 40)
    }
    
    @Test func theLimitNeverCutsAnEmojiOrAnAccent() {
        let draft = RoutineDraft()
        let model = name(draft)
        let family = "👨‍👩‍👧‍👦"
        let accent = "e\u{301}"
        draft.name = String(repeating: "a", count: 39) + family + "x"
        model.limitName()
        #expect(draft.name == String(repeating: "a", count: 39) + family)
        
        draft.name = String(repeating: accent, count: 45)
        model.limitName()
        #expect(draft.name == String(repeating: accent, count: 40))
        #expect(draft.name.unicodeScalars.count == 80)
        
        // Text within the limit is left exactly as typed
        draft.name = "Café " + accent
        model.limitName()
        #expect(draft.name == "Café " + accent)
    }
}
