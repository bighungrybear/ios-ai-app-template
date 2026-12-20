//
//  NameRoutineViewModel.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI
import Combine

/// Step 2 of the create flow.
@Observable
final class NameRoutineViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    
    /// What this screen asks its coordinator to do
    enum Event {
        case finished
        case cancelled
    }
    
    // MARK: - Properties
    
    let screenId: ScreenId
    let draft: RoutineDraft
    
    var eventSubject = PassthroughSubject<Event, Never>()
    var cancellables = Set<AnyCancellable>()
    
    private var hasSaved = false
    
    @ObservationIgnored
    @InjectableProperty private var store: AppDataStore
    
    // MARK: - Init
    
    init(screenId: ScreenId, draft: RoutineDraft) {
        self.screenId = screenId
        self.draft = draft
    }
    
    // MARK: - Public API
    
    /// The picked exercises in order
    var exercises: [Exercise] { draft.exerciseIDs.compactMap { Catalog.exercise(id: $0) } }
    
    var totalMinutes: Int { exercises.reduce(0) { $0 + $1.minutes } }
    
    var totalCalories: Int { store.calories(exercises) }
    
    /// Keeps the name within the limit while the user types or pastes. It counts characters,
    /// so an emoji or a letter with an accent is never cut, and it leaves shorter text alone.
    func limitName() {
        if draft.name.count > NameRule.limit {
            draft.name = String(draft.name.prefix(NameRule.limit))
        }
    }
    
    /// Saves the routine and closes the flow. A second tap does nothing.
    func save() {
        guard draft.canSave, !hasSaved else { return }
        hasSaved = true
        store.addRoutine(name: draft.name, exerciseIDs: draft.exerciseIDs)
        eventSubject.send(.finished)
    }
    
    func cancel() {
        eventSubject.send(.cancelled)
    }
}
