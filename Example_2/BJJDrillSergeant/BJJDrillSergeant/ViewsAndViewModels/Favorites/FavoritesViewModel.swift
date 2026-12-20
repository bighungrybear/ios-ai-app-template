//
//  FavoritesViewModel.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI
import Combine

/// The user's favorite workouts and exercises.
@Observable
final class FavoritesViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    
    /// What this screen asks its coordinator to do
    enum Event {
        case openWorkout(WorkoutItem)
        case openExercise(Exercise)
    }
    
    // MARK: - Properties
    
    let screenId: ScreenId
    
    var eventSubject = PassthroughSubject<Event, Never>()
    var cancellables = Set<AnyCancellable>()
    
    var filter = ItemFilter.all
    
    @ObservationIgnored
    @InjectableProperty private var store: AppDataStore
    
    // MARK: - Init
    
    init(screenId: ScreenId) {
        self.screenId = screenId
    }
    
    // MARK: - Public API
    
    /// The favorites in the filter, last added first. Ids that are no longer in the catalog are skipped.
    var items: [ListedItem] {
        store.favorites.compactMap { favorite in
            switch favorite {
            case .workout(let id):
                guard filter != .exercises, let workout = Catalog.workout(id: id) else { return nil }
                return .workout(.builtIn(workout))
            case .exercise(let id):
                guard filter != .workouts, let exercise = Catalog.exercise(id: id) else { return nil }
                return .exercise(exercise)
            }
        }
    }
    
    var emptyMessage: String {
        switch filter {
        case .all: "No favorites yet. Tap a star to add one."
        case .workouts: "No favorite workouts yet."
        case .exercises: "No favorite exercises yet."
        }
    }
    
    func calories(for item: ListedItem) -> Int {
        store.calories(item.exercises)
    }
    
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
