//
//  InjectableContainer+Preview.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// A container for SwiftUI previews and tests.

import Foundation

extension InjectableContainer {
    
    /// A container with everything screens need, for previews and tests.
    /// It saves in memory only, so it never touches the app's files.
    static func makePreview() -> InjectableContainer {
        let container = InjectableContainer()
        container.store(AppModel.shared)
        let storage = InMemoryStorageService()
        container.store(storage as StorageServiceProtocol)
        container.store(AppClock.live)
        container.store(VideoOpenerService() as VideoOpenerProtocol)
        container.store(AppDataStore(storage: storage, clock: .live))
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
