//
//  Calories.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation

nonisolated enum Calories {
    
    /// Used when the profile has no weight.
    static let defaultWeightKg = 75.0
    
    /// Intensity x weight x minutes / 60, added up and rounded to the nearest 5, halves up.
    static func estimate(_ exercises: [Exercise], weightKg: Double?) -> Int {
        let effort = exercises.reduce(0) { $0 + $1.intensity * $1.minutes }
        let calories = Double(effort) * (weightKg ?? defaultWeightKg) / 60
        return Int((calories / 5).rounded(.toNearestOrAwayFromZero)) * 5
    }
}
