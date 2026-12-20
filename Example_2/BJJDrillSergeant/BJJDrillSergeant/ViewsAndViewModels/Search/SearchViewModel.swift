//
//  SearchViewModel.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI
import Combine

/// Finds workouts, routines and exercises.
@Observable
final class SearchViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    
    /// What this screen asks its coordinator to do
    enum Event {
        case openWorkout(WorkoutItem)
        case openExercise(Exercise)
    }
    
    // MARK: - Properties
    
    let screenId: ScreenId
    
    var eventSubject = PassthroughSubject<Event, Never>()
    var cancellables = Set<AnyCancellable>()
    
    var query = ""
    var filter = ItemFilter.all
    
    @ObservationIgnored
    @InjectableProperty private var store: AppDataStore
    
    // MARK: - Init
    
    init(screenId: ScreenId) {
        self.screenId = screenId
    }
    
    // MARK: - Public API
    
    var results: [ListedItem] {
        SearchRules.results(for: query, filter: filter, routines: store.routines)
    }
    
    func calories(for item: ListedItem) -> Int {
        store.calories(item.exercises)
    }
    
    /// Nil for a routine, which has no star
    func isFavorite(_ item: ListedItem) -> Bool? {
        item.favorite.map { store.isFavorite($0) }
    }
    
    func toggleFavorite(_ item: ListedItem) {
        if let favorite = item.favorite {
            store.toggleFavorite(favorite)
        }
    }
    
    func open(_ item: ListedItem) {
        switch item {
        case .workout(let workout): openWorkout(workout)
        case .exercise(let exercise): openExercise(exercise)
        }
    }
    
    func openWorkout(_ item: WorkoutItem) {
        eventSubject.send(.openWorkout(item))
    }
    
    func openExercise(_ exercise: Exercise) {
        eventSubject.send(.openExercise(exercise))
    }
}
