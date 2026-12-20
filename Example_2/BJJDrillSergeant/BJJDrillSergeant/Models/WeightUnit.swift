//
//  WeightUnit.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation

/// The unit a weight is entered and shown in. Weights are always saved in kg.
nonisolated enum WeightUnit {
    case kilograms
    case pounds
    
    private static let kgPerPound = 0.45359237
    
    init(locale: Locale) {
        self = locale.measurementSystem == .us ? .pounds : .kilograms
    }
    
    var symbol: String {
        switch self {
        case .kilograms: "kg"
        case .pounds: "lb"
        }
    }
    
    func fromKg(_ kg: Double) -> Double {
        switch self {
        case .kilograms: kg
        case .pounds: kg / Self.kgPerPound
        }
    }
    
    func toKg(_ value: Double) -> Double {
        switch self {
        case .kilograms: value
        case .pounds: value * Self.kgPerPound
        }
    }
}
