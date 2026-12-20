//
//  HomeViewModel.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI
import Combine

/// The Home tab: greeting, banner and recommended workouts.
@Observable
final class HomeViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    
    /// What this screen asks its coordinator to do
    enum Event {
        case openWorkout(WorkoutItem)
        case openWorkoutsTab
        case openSearch
        case openProfile
    }
    
    // MARK: - Properties
    
    let screenId: ScreenId
    
    var eventSubject = PassthroughSubject<Event, Never>()
    var cancellables = Set<AnyCancellable>()
    
    @ObservationIgnored
    @InjectableProperty private var store: AppDataStore
    
    // MARK: - Init
    
    init(screenId: ScreenId) {
        self.screenId = screenId
    }
    
    // MARK: - Display
    
    /// "Hi, <name>", or the app's name while the profile has none
    var title: String {
        let name = store.profile.name
        return name.isEmpty ? "BJJ Drill Sergeant" : "Hi, \(name)"
    }
    
    let subtitle = "Drill. Sweat. Repeat."
    
    var recommended: [Workout] {
        Catalog.recommended
    }
    
    func calories(for workout: Workout) -> Int {
        store.calories(workout.exercises)
    }
    
    func minutes(for workout: Workout) -> Int {
        WorkoutItem.builtIn(workout).minutes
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
    
    func openWorkoutsTab() {
        eventSubject.send(.openWorkoutsTab)
    }
    
    func openSearch() {
        eventSubject.send(.openSearch)
    }
    
    func openProfile() {
        eventSubject.send(.openProfile)
    }
}
