//
//  InjectableContainer+Ext.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// Dependency injection container setup using InjectableContainer

import Foundation

/// Registry for all app dependencies
extension InjectableContainer {
    
    /// Registers all dependencies. Called once at app startup by `MainApp`.
    ///
    /// - Parameter defaults: Where settings are saved. Tests pass their own suite.
    func registerAll(defaults: UserDefaults = .standard) {
        // Settings saved on the device (survive relaunch)
        let settings = UserDefaultsServiceImpl(userDefaults: defaults) as UserDefaultsServiceProtocol
        store(settings)
        
        // App lifecycle events
        store(AppModel.shared)
        
        // Data shared between screens while the app runs (lost on quit)
        store(AppDataStore())
        
        // Recipes (fake, in memory)
        store(InMemoryRecipeService(defaults: settings) as RecipeServiceProtocol)
        
        // Navigation: owns the stack, creates view models
        store(AppCoordinator())
    }
}
