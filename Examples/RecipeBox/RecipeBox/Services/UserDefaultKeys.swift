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
    
    // MARK: - Debug flags
    
    /// Debug builds only: makes loading recipes fail, to try the error state.
    case simulateLoadFailure
    
    /// Default value for a debug flag, or nil for a normal setting.
    ///
    /// A key that returns a value here becomes an in-memory debug flag in debug builds:
    /// reads start at this default, writes are kept in memory only, and everything resets on
    /// the next launch. Release builds always return nil, so no debug flag ships.
    ///
    /// ```swift
    /// case simulateSlowNetwork
    /// ...
    /// case .simulateSlowNetwork: return false
    /// ```
    var flagDefault: Bool? {
        #if DEBUG
        switch self {
        case .cookingPresentation:
            return nil
        case .simulateLoadFailure:
            return false
        }
        #else
        return nil
        #endif
    }
}
