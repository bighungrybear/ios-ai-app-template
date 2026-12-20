//
//  Profile.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation

nonisolated struct Profile: Equatable, Codable {
    var name = ""
    var weightKg: Double?
    
    /// The weights in kg that can be entered.
    static let weightRange = 30.0...250.0
}

/// The rule for names the user types: the profile's and a routine's.
nonisolated enum NameRule {
    static let limit = 40
    
    /// The name without spaces at the ends and cut to the limit. Empty if nothing is left.
    static func cleaned(_ name: String) -> String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        // Trim again: the cut can leave a space at the end
        return String(trimmed.prefix(limit)).trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
