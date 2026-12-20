//
//  Workout.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation

nonisolated enum Level: String, CaseIterable {
    case beginner
    case intermediate
    case advanced
    
    var title: String { rawValue.capitalized }
}

/// A built-in workout.
nonisolated struct Workout: Identifiable, Hashable {
    let id: String
    let name: String
    let summary: String
    let imageName: String
    let level: Level
    let exercises: [Exercise]
}

/// A workout the user made.
nonisolated struct Routine: Identifiable, Hashable, Codable {
    let id: UUID
    let name: String
    let exerciseIDs: [Int]
    let createdAt: Date
    
    /// The picked exercises in order, without any that no longer exist.
    var exercises: [Exercise] {
        exerciseIDs.compactMap { Catalog.exercise(id: $0) }
    }
}

/// What the workout screen can show and finish.
nonisolated enum WorkoutItem: Hashable {
    case builtIn(Workout)
    case routine(Routine)
    
    var name: String {
        switch self {
        case .builtIn(let workout): workout.name
        case .routine(let routine): routine.name
        }
    }
    
    var exercises: [Exercise] {
        switch self {
        case .builtIn(let workout): workout.exercises
        case .routine(let routine): routine.exercises
        }
    }
    
    var minutes: Int {
        exercises.reduce(0) { $0 + $1.minutes }
    }
}
