//
//  UserDefaultKeys.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// Every key the app saves in UserDefaults, in one place.

import Foundation

/// Keys for values saved with `UserDefaultsService`. Add a case per setting; the raw value
/// is the key in UserDefaults, so don't rename a case once the app has shipped.
enum UserDefaultKeys: String, CaseIterable {
    
    // MARK: - App settings
    
    /// How the cooking flow is shown: a `CookingPresentation` raw value.
    case cookingPresentation
}
