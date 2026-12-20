//
//  PickExercisesViewModel.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI
import Combine

/// Step 1 of the create flow.
@Observable
final class PickExercisesViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    
    /// What this screen asks its coordinator to do
    enum Event {
        case next
        case cancelled
    }
    
    // MARK: - Properties
    
    let screenId: ScreenId
    let draft: RoutineDraft
    
    var eventSubject = PassthroughSubject<Event, Never>()
    var cancellables = Set<AnyCancellable>()
    
    // MARK: - Init
    
    init(screenId: ScreenId, draft: RoutineDraft) {
        self.screenId = screenId
        self.draft = draft
    }
    
    // MARK: - Public API
    
    /// All exercises by level, in catalog order
    var groups: [(level: Level, exercises: [Exercise])] {
        Level.allCases.map { level in
            (level, Catalog.workouts(for: level).flatMap(\.exercises))
        }
    }
    
    func toggle(_ exercise: Exercise) {
        draft.toggle(exercise.id)
    }
    
    /// The exercise's place in the routine, from 1. Nil if it is not picked.
    func position(of exercise: Exercise) -> Int? {
        draft.position(of: exercise.id)
    }
    
    func accessibilityValue(for exercise: Exercise) -> String {
        position(of: exercise).map { "Picked, number \($0)" } ?? "Not picked"
    }
    
    func goOn() {
        guard draft.canGoOn else { return }
        eventSubject.send(.next)
    }
    
    func cancel() {
        eventSubject.send(.cancelled)
    }
}
