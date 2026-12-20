//
//  RoutinesViewModel.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI
import Combine

/// The Routines tab: the user's own routines.
@Observable
final class RoutinesViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    
    /// What this screen asks its coordinator to do
    enum Event {
        case openWorkout(WorkoutItem)
        case createRoutine
        case openSearch
        case openProfile
    }
    
    // MARK: - Properties
    
    let screenId: ScreenId
    
    var eventSubject = PassthroughSubject<Event, Never>()
    var cancellables = Set<AnyCancellable>()
    
    @ObservationIgnored
    @InjectableProperty private var store: AppDataStore
    
    /// The routine the user was asked about. It stays after the alert closes, so the alert's title does not change while it fades out.
    private(set) var routineToDelete: Routine?
    
    var isAskingToDelete = false
    
    var routines: [Routine] { store.routines }
    
    // MARK: - Init
    
    init(screenId: ScreenId) {
        self.screenId = screenId
    }
    
    // MARK: - Public API
    
    func calories(for routine: Routine) -> Int {
        store.calories(routine.exercises)
    }
    
    func askToDelete(_ routine: Routine) {
        routineToDelete = routine
        isAskingToDelete = true
    }
    
    /// Deletes exactly this routine, by its id.
    func confirmDelete(_ routine: Routine) {
        isAskingToDelete = false
        store.deleteRoutine(id: routine.id)
    }
    
    func cancelDelete() {
        isAskingToDelete = false
    }
    
    func openWorkout(_ item: WorkoutItem) {
        eventSubject.send(.openWorkout(item))
    }
    
    func createRoutine() {
        eventSubject.send(.createRoutine)
    }
    
    func openSearch() {
        eventSubject.send(.openSearch)
    }
    
    func openProfile() {
        eventSubject.send(.openProfile)
    }
}
