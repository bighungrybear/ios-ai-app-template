//
//  UserDefaultsService.swift
//  BasicTemplate
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// Lightweight wrapper around UserDefaults with dependency injection
// support and optional in-memory debug flags.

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
///
/// Notes on `flagDefault` handling:
/// - Keys with a non-nil `flagDefault` are treated as **in-memory feature flags**.
/// - Reads for those keys come from an in-memory cache, seeded with `flagDefault`.
/// - Writes update only the in-memory cache (not persistent UserDefaults).
/// - This makes debug flags:
///   - Reset on cold app start.
///   - Safe to tweak during a session without polluting persisted defaults.
final class UserDefaultsServiceImpl: UserDefaultsServiceProtocol {
    private let userDefaults: UserDefaults
    
    // In-memory cache for keys with `flagDefault` (non-persistent).
    private var memoryCache: [UserDefaultKeys: Bool] = [:]
    private let cacheLock = NSLock()
    
    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }
    
    /// Get boolean value from memory cache or cold-boot default.
    /// Only used for keys with `flagDefault` (which are always Bool).
    private func getBoolFromMemoryCache(for key: UserDefaultKeys) -> Bool {
        cacheLock.lock()
        defer { cacheLock.unlock() }
        
        return memoryCache[key] ?? key.flagDefault ?? false
    }
    
    /// Set value in memory cache.
    private func setInMemoryCache(_ value: Bool, for key: UserDefaultKeys) {
        cacheLock.lock()
        defer { cacheLock.unlock() }
        
        memoryCache[key] = value
    }
    
    // MARK: - UserDefaultsServiceProtocol
    
    func bool(forKey key: UserDefaultKeys) -> Bool {
        key.flagDefault != nil
            ? getBoolFromMemoryCache(for: key)
            : userDefaults.bool(forKey: key.rawValue)
    }
    
    func set(_ value: Bool, forKey key: UserDefaultKeys) {
        if key.flagDefault != nil {
            setInMemoryCache(value, for: key)
        } else {
            userDefaults.set(value, forKey: key.rawValue)
        }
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

/// Simple in-memory mock implementation for testing.
///
/// This can be registered in your DI container for unit tests so
/// that tests do not touch real UserDefaults.
final class MockUserDefaultsService: UserDefaultsServiceProtocol {
    private var storage: [String: Any] = [:]
    private let lock = NSLock()
    
    func bool(forKey key: UserDefaultKeys) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        
        return storage[key.rawValue] as? Bool ?? key.flagDefault ?? false
    }
    
    func set(_ value: Bool, forKey key: UserDefaultKeys) {
        lock.lock()
        defer { lock.unlock() }
        
        storage[key.rawValue] = value
    }
    
    func object(forKey key: UserDefaultKeys) -> Any? {
        lock.lock()
        defer { lock.unlock() }
        
        return storage[key.rawValue]
    }
    
    func set(_ value: Any?, forKey key: UserDefaultKeys) {
        lock.lock()
        defer { lock.unlock() }
        
        if let value = value {
            storage[key.rawValue] = value
        } else {
            storage.removeValue(forKey: key.rawValue)
        }
    }
    
    func array(forKey key: UserDefaultKeys) -> [Any]? {
        lock.lock()
        defer { lock.unlock() }
        
        return storage[key.rawValue] as? [Any]
    }
    
    func integer(forKey key: UserDefaultKeys) -> Int {
        lock.lock()
        defer { lock.unlock() }
        
        return storage[key.rawValue] as? Int ?? 0
    }
    
    func set(_ value: Int, forKey key: UserDefaultKeys) {
        lock.lock()
        defer { lock.unlock() }
        
        storage[key.rawValue] = value
    }
    
    func removeObject(forKey key: UserDefaultKeys) {
        lock.lock()
        defer { lock.unlock() }
        
        storage.removeValue(forKey: key.rawValue)
    }
    
    func synchronize() {
        // No-op for mock
    }
    
    /// Clear all stored values (useful for test cleanup).
    func clear() {
        lock.lock()
        defer { lock.unlock() }
        storage.removeAll()
    }
}

