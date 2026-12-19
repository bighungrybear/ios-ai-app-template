//
//  UserDefaultKeys.swift
//  BasicTemplate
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
    
    /// Placeholder setting (an enum with a raw type needs at least one case). Rename or replace it.
    case hasSeenWelcome
    
    // MARK: - Debug flags
    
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
        case .hasSeenWelcome:
            return nil
        }
        #else
        return nil
        #endif
    }
}
