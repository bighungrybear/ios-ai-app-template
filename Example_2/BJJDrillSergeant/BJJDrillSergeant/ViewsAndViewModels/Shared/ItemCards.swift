//
//  ItemCards.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// The tappable cards of workouts, routines and exercises in lists.

import SwiftUI

/// A built-in workout, or a routine without a summary and star.
/// The top right corner of a routine's card is free for an overlay.
struct WorkoutCard: View {
    private let item: WorkoutItem
    private let calories: Int
    private let isFavorite: Bool?
    private let onOpen: () -> Void
    private let onToggleFavorite: (() -> Void)?
    
    var body: some View {
        Button(action: onOpen) {
            WideCard {
                switch item {
                case .builtIn(let workout):
                    CoverPicture(workout.imageName)
                case .routine(let routine):
                    if let first = routine.exercises.first {
                        ExercisePicture(url: first.pictureURL, crop: first.pictureCrop)
                    }
                }
            } details: {
                Text(item.name)
                    .font(.headline)
                if let summary {
                    Text(summary)
                        .font(.caption)
                }
                WrappingRow {
                    StatLabel(Format.minutes(item.minutes), systemImage: "clock.fill")
                    StatLabel(Format.calories(calories), systemImage: "flame.fill")
                    StatLabel(exerciseCount, systemImage: "figure.martial.arts")
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            [item.name, summary, Format.minutes(item.minutes), Format.calories(calories), exerciseCount]
                .compactMap { $0 }
                .joined(separator: ", ")
        )
        .accessibilityIdentifier(identifier)
        .overlay(alignment: .topTrailing) {
            if case .builtIn(let workout) = item, let isFavorite, let onToggleFavorite {
                StarButton(
                    isOn: isFavorite,
                    itemName: workout.name,
                    id: "star.workout.\(workout.id)",
                    action: onToggleFavorite
                )
            }
        }
    }
    
    private var summary: String? {
        guard case .builtIn(let workout) = item else { return nil }
        return workout.summary
    }
    
    private var exerciseCount: String {
        item.exercises.count == 1 ? "1 exercise" : "\(item.exercises.count) exercises"
    }
    
    private var identifier: String {
        switch item {
        case .builtIn(let workout): "workout.\(workout.id)"
        case .routine(let routine): "routine.card.\(routine.name)"
        }
    }
    
    init(
        item: WorkoutItem,
        calories: Int,
        isFavorite: Bool?,
        onOpen: @escaping () -> Void,
        onToggleFavorite: (() -> Void)?
    ) {
        self.item = item
        self.calories = calories
        self.isFavorite = isFavorite
        self.onOpen = onOpen
        self.onToggleFavorite = onToggleFavorite
    }
}

struct ExerciseCard: View {
    private let exercise: Exercise
    private let calories: Int
    private let isFavorite: Bool
    private let onOpen: () -> Void
    private let onToggleFavorite: () -> Void
    
    var body: some View {
        Button(action: onOpen) {
            WideCard {
                ExercisePicture(url: exercise.pictureURL, crop: exercise.pictureCrop)
            } details: {
                Text(exercise.name)
                    .font(.headline)
                Text(exercise.amount)
                    .font(.caption)
                WrappingRow {
                    StatLabel(Format.minutes(exercise.minutes), systemImage: "clock.fill")
                    StatLabel(Format.calories(calories), systemImage: "flame.fill")
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            [exercise.name, exercise.amount, Format.minutes(exercise.minutes), Format.calories(calories)]
                .joined(separator: ", ")
        )
        .accessibilityIdentifier("exercise.\(exercise.id)")
        .overlay(alignment: .topTrailing) {
            StarButton(
                isOn: isFavorite,
                itemName: exercise.name,
                id: "star.exercise.\(exercise.id)",
                action: onToggleFavorite
            )
        }
    }
    
    init(
        exercise: Exercise,
        calories: Int,
        isFavorite: Bool,
        onOpen: @escaping () -> Void,
        onToggleFavorite: @escaping () -> Void
    ) {
        self.exercise = exercise
        self.calories = calories
        self.isFavorite = isFavorite
        self.onOpen = onOpen
        self.onToggleFavorite = onToggleFavorite
    }
}

#Preview("Workouts") {
    let routine = Routine(id: UUID(), name: "Monday warm-up", exerciseIDs: [8], createdAt: .now)
    VStack(spacing: Layout.cardSpacing) {
        WorkoutCard(
            item: .builtIn(Catalog.workouts[0]), calories: 95, isFavorite: true,
            onOpen: {}, onToggleFavorite: {}
        )
        WorkoutCard(
            item: .routine(routine), calories: 30, isFavorite: nil,
            onOpen: {}, onToggleFavorite: nil
        )
    }
    .padding(.horizontal, Layout.sideMargin)
    .screenBackground()
}

#Preview("Exercises") {
    VStack(spacing: Layout.cardSpacing) {
        ForEach(Catalog.exercises.prefix(3)) { exercise in
            ExerciseCard(
                exercise: exercise, calories: 30, isFavorite: exercise.id == 1,
                onOpen: {}, onToggleFavorite: {}
            )
        }
    }
    .padding(.horizontal, Layout.sideMargin)
    .screenBackground()
}
