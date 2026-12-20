//
//  WorkoutsViewModel.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI
import Combine

/// The Workouts tab: the built-in workouts of one level.
@Observable
final class WorkoutsViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    
    /// What this screen asks its coordinator to do
    enum Event {
        case openWorkout(WorkoutItem)
        case openSearch
        case openProfile
    }
    
    // MARK: - Properties
    
    let screenId: ScreenId
    
    /// The selected level
    var level = Level.beginner
    
    var eventSubject = PassthroughSubject<Event, Never>()
    var cancellables = Set<AnyCancellable>()
    
    @ObservationIgnored
    @InjectableProperty private var store: AppDataStore
    
    // MARK: - Init
    
    init(screenId: ScreenId) {
        self.screenId = screenId
    }
    
    // MARK: - Display
    
    let levels = Level.allCases.map { ($0, $0.title) }
    
    var workouts: [Workout] {
        Catalog.workouts(for: level)
    }
    
    func calories(for workout: Workout) -> Int {
        store.calories(workout.exercises)
    }
    
    func isFavorite(_ workout: Workout) -> Bool {
        store.isFavorite(.workout(workout.id))
    }
    
    func toggleFavorite(_ workout: Workout) {
        store.toggleFavorite(.workout(workout.id))
    }
    
    // MARK: - Public API
    
    func openWorkout(_ item: WorkoutItem) {
        eventSubject.send(.openWorkout(item))
    }
    
    func openSearch() {
        eventSubject.send(.openSearch)
    }
    
    func openProfile() {
        eventSubject.send(.openProfile)
    }
}
