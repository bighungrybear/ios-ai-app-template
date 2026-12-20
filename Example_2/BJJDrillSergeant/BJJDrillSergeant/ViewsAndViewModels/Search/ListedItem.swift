//
//  ListedItem.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// What Search and Favorites list: one type, the rules for finding it and one card for it.

import SwiftUI

/// The choices of the filter on Search and Favorites. Routines count as workouts.
nonisolated enum ItemFilter: Hashable {
    case all
    case workouts
    case exercises
    
    static let options: [(ItemFilter, String)] = [(.all, "All"), (.workouts, "Workouts"), (.exercises, "Exercises")]
}

nonisolated enum ListedItem: Hashable, Identifiable {
    case workout(WorkoutItem)
    case exercise(Exercise)
    
    var id: String {
        switch self {
        case .workout(.builtIn(let workout)): "workout.\(workout.id)"
        case .workout(.routine(let routine)): "routine.\(routine.id)"
        case .exercise(let exercise): "exercise.\(exercise.id)"
        }
    }
    
    /// Nil for a routine, which has no star
    var favorite: Favorite? {
        switch self {
        case .workout(.builtIn(let workout)): .workout(workout.id)
        case .workout(.routine): nil
        case .exercise(let exercise): .exercise(exercise.id)
        }
    }
    
    var exercises: [Exercise] {
        switch self {
        case .workout(let item): item.exercises
        case .exercise(let exercise): [exercise]
        }
    }
}

/// The card of a listed item, with a star when it can have one.
struct ListedItemCard: View {
    private let item: ListedItem
    private let calories: Int
    private let isFavorite: Bool?
    private let onOpen: () -> Void
    private let onToggleFavorite: () -> Void
    
    var body: some View {
        switch item {
        case .workout(let workout):
            WorkoutCard(
                item: workout, calories: calories, isFavorite: isFavorite,
                onOpen: onOpen, onToggleFavorite: isFavorite == nil ? nil : onToggleFavorite
            )
        case .exercise(let exercise):
            ExerciseCard(
                exercise: exercise, calories: calories, isFavorite: isFavorite ?? false,
                onOpen: onOpen, onToggleFavorite: onToggleFavorite
            )
        }
    }
    
    init(
        item: ListedItem,
        calories: Int,
        isFavorite: Bool?,
        onOpen: @escaping () -> Void,
        onToggleFavorite: @escaping () -> Void
    ) {
        self.item = item
        self.calories = calories
        self.isFavorite = isFavorite
        self.onOpen = onOpen
        self.onToggleFavorite = onToggleFavorite
    }
}
