//
//  InjectableContainer+Preview.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// A container for SwiftUI previews and tests.

import Foundation

extension InjectableContainer {
    
    /// A container with everything screens need, with settings kept in a separate
    /// `UserDefaults` suite so previews and tests never touch the app's real settings.
    static func makePreview(defaults: UserDefaults = UserDefaults(suiteName: "preview") ?? .standard) -> InjectableContainer {
        let container = InjectableContainer()
        let settings = UserDefaultsServiceImpl(userDefaults: defaults) as UserDefaultsServiceProtocol
        container.store(settings)
        container.store(AppModel.shared)
        container.store(AppDataStore())
        container.store(InMemoryRecipeService(delay: .zero, defaults: settings) as RecipeServiceProtocol)
        return container
    }
    
    /// Make `current` a preview container, once. Call it at the top of a `#Preview`:
    ///
    /// ```swift
    /// #Preview {
    ///     let _ = InjectableContainer.preparePreview()
    ///     NavigationStack { HomeScreen<AppCoordinator.ScreenId>(viewModel: ...) }
    /// }
    /// ```
    @discardableResult
    static func preparePreview() -> InjectableContainer {
        if let prepared = previewContainer {
            return prepared
        }
        let container = makePreview()
        previewContainer = container
        current = container
        return container
    }
    
    private static var previewContainer: InjectableContainer?
}
