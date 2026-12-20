//
//  WeightText.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation

/// Shows, reads and checks weights as text, for Profile and Edit profile.
nonisolated enum WeightText {

    /// What the user typed
    enum Entry: Equatable {
        case empty
        case value(Double)
        case invalid
    }

    /// The number without its unit, with at most one decimal, such as "75" or "165.3".
    static func number(kg: Double, unit: WeightUnit, locale: Locale) -> String {
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.usesGroupingSeparator = false
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 1
        formatter.roundingMode = .halfUp
        let value = unit.fromKg(kg)
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "%.1f", value)
    }

    /// "75 kg", or "–" without a weight.
    static func shown(kg: Double?, unit: WeightUnit, locale: Locale) -> String {
        guard let kg else { return "–" }
        return "\(number(kg: kg, unit: unit, locale: locale)) \(unit.symbol)"
    }

    /// Reads digits with a point or the region's decimal separator. Nothing else is accepted:
    /// no signs, exponents, words or grouping.
    static func entry(_ text: String, locale: Locale) -> Entry {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return .empty }
        let separators: [Character] = [".", locale.decimalSeparator?.first ?? "."]
        var number = ""
        var hasSeparator = false
        var hasDigit = false
        for character in trimmed {
            if separators.contains(character) {
                if hasSeparator { return .invalid }
                hasSeparator = true
                number.append(".")
            } else if character.unicodeScalars.allSatisfy({ $0.properties.numericType == .decimal }),
                      let digit = character.wholeNumberValue {
                hasDigit = true
                number.append(String(digit))
            } else {
                return .invalid
            }
        }
        guard hasDigit, let value = Double(number), value.isFinite else { return .invalid }
        return .value(value)
    }

    /// Whether the weight in this unit is inside `Profile.weightRange`.
    static func isInRange(_ value: Double, unit: WeightUnit) -> Bool {
        Profile.weightRange.contains(unit.toKg(value))
    }

    /// The limits in the unit, rounded inwards so that every number shown is valid, such as "67 to 551 lb".
    static func rangeText(unit: WeightUnit) -> String {
        let low = Int(unit.fromKg(Profile.weightRange.lowerBound).rounded(.up))
        let high = Int(unit.fromKg(Profile.weightRange.upperBound).rounded(.down))
        return "\(low) to \(high) \(unit.symbol)"
    }
}
