//
//  InjectableContainer+Ext.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// Dependency injection container setup using InjectableContainer

import Foundation

/// Registry for all app dependencies
extension InjectableContainer {
    
    /// Registers all dependencies. Called once at app startup by `MainApp`.
    func registerAll() {
        // App lifecycle events
        store(AppModel.shared)
        
        // Services
        let storage = FileStorageService(directory: .applicationSupportDirectory.appending(path: "BJJDrillSergeant"))
        store(storage as StorageServiceProtocol)
        store(AppClock.live)
        store(VideoOpenerService() as VideoOpenerProtocol)
        
        // The user's data, read from the device on first use
        register(AppDataStore.self, lifetime: .lazySingleton) {
            AppDataStore(storage: storage, clock: .live)
        }
        
        // Navigation: owns the tabs, each with its own stack
        store(TabCoordinator())
    }
}
