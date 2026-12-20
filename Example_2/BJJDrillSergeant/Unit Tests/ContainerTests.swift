//
//  ContainerTests.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// Arrange, act, assert.

import Foundation
import Testing
@testable import BJJDrillSergeant

@MainActor
struct ContainerTests {
    
    @Test func registerAllProvidesEverythingTheAppResolves() {
        let container = InjectableContainer()
        InjectableContainer.withContainer(container) {
            container.registerAll()
        }
        #expect(container.isRegistered(AppModel.self))
        #expect(container.isRegistered(StorageServiceProtocol.self))
        #expect(container.isRegistered(AppClock.self))
        #expect(container.isRegistered(VideoOpenerProtocol.self))
        #expect(container.isRegistered(AppDataStore.self))
        #expect(container.isRegistered(TabCoordinator.self))
    }
    
    @Test func thePreviewContainerSavesInMemoryOnly() {
        let container = InjectableContainer.makePreview()
        #expect(container.resolve(StorageServiceProtocol.self) is InMemoryStorageService)
        #expect(container.isRegistered(AppClock.self))
        #expect(container.isRegistered(VideoOpenerProtocol.self))
        #expect(container.resolve(AppDataStore.self).routines.isEmpty)
    }
}
