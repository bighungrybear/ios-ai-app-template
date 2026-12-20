//
//  UserDefaultsService.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// Lightweight wrapper around UserDefaults with dependency injection support.

import Foundation

/// Protocol for UserDefaults storage operations.
///
/// Screens and services use this protocol, so tests can pass an implementation
/// backed by their own `UserDefaults` suite (or a fake).
protocol UserDefaultsServiceProtocol {
    /// Get boolean value for key.
    func bool(forKey key: UserDefaultKeys) -> Bool
    
    /// Set boolean value for key.
    func set(_ value: Bool, forKey key: UserDefaultKeys)
    
    /// Get object value for key.
    func object(forKey key: UserDefaultKeys) -> Any?
    
    /// Set object value for key.
    func set(_ value: Any?, forKey key: UserDefaultKeys)
    
    /// Get array value for key.
    func array(forKey key: UserDefaultKeys) -> [Any]?
    
    /// Get integer value for key.
    func integer(forKey key: UserDefaultKeys) -> Int
    
    /// Set integer value for key.
    func set(_ value: Int, forKey key: UserDefaultKeys)
    
    /// Remove object for key.
    func removeObject(forKey key: UserDefaultKeys)
    
    /// Synchronize UserDefaults (forces write to disk).
    func synchronize()
}

/// Default implementation, backed by `UserDefaults.standard` unless another suite is passed in.
final class UserDefaultsServiceImpl: UserDefaultsServiceProtocol {
    private let userDefaults: UserDefaults
    
    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }
    
    // MARK: - UserDefaultsServiceProtocol
    
    func bool(forKey key: UserDefaultKeys) -> Bool {
        userDefaults.bool(forKey: key.rawValue)
    }
    
    func set(_ value: Bool, forKey key: UserDefaultKeys) {
        userDefaults.set(value, forKey: key.rawValue)
    }
    
    func object(forKey key: UserDefaultKeys) -> Any? {
        userDefaults.object(forKey: key.rawValue)
    }
    
    func set(_ value: Any?, forKey key: UserDefaultKeys) {
        userDefaults.set(value, forKey: key.rawValue)
    }
    
    func array(forKey key: UserDefaultKeys) -> [Any]? {
        userDefaults.array(forKey: key.rawValue)
    }
    
    func integer(forKey key: UserDefaultKeys) -> Int {
        userDefaults.integer(forKey: key.rawValue)
    }
    
    func set(_ value: Int, forKey key: UserDefaultKeys) {
        userDefaults.set(value, forKey: key.rawValue)
    }
    
    func removeObject(forKey key: UserDefaultKeys) {
        userDefaults.removeObject(forKey: key.rawValue)
    }
    
    func synchronize() {
        userDefaults.synchronize()
    }
}
