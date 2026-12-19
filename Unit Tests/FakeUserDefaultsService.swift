//
//  FakeUserDefaultsService.swift
//  BasicTemplate
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation
@testable import BasicTemplate

/// In-memory `UserDefaultsServiceProtocol` for tests, so they never touch real UserDefaults.
/// Register it in a test container: `container.store(FakeUserDefaultsService() as UserDefaultsServiceProtocol)`.
final class FakeUserDefaultsService: UserDefaultsServiceProtocol {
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
        // Nothing to write
    }
    
    /// Clear all stored values (useful for test cleanup).
    func clear() {
        lock.lock()
        defer { lock.unlock() }
        storage.removeAll()
    }
}
