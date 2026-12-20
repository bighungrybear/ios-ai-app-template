//
//  CookingPresentation.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// How the cooking flow is shown, and where that choice is saved.

import Foundation

/// How the cooking flow appears over the recipe.
nonisolated enum CookingPresentation: String, CaseIterable, Sendable {
    case sheet, fullScreen, overlay
    
    /// Used when nothing is saved or the saved value is unknown. The only place this is decided.
    static let defaultValue: CookingPresentation = .fullScreen
    
    /// Name shown in the settings menu.
    var title: String {
        switch self {
        case .sheet: return "Sheet"
        case .fullScreen: return "Full screen"
        case .overlay: return "Overlay"
        }
    }
    
    /// The saved choice, or `defaultValue` when missing or unknown.
    @MainActor static func saved(in defaults: UserDefaultsServiceProtocol) -> CookingPresentation {
        let raw = defaults.object(forKey: .cookingPresentation) as? String
        return raw.flatMap(CookingPresentation.init(rawValue:)) ?? defaultValue
    }
    
    /// Saves this choice under `UserDefaultKeys.cookingPresentation`.
    @MainActor func save(to defaults: UserDefaultsServiceProtocol) {
        defaults.set(rawValue, forKey: .cookingPresentation)
    }
}
