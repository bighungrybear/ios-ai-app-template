//
//  BasicTests.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// Arrange, act, assert. Each test gets its own UserDefaults suite so tests run in
// parallel without touching each other or the app's real settings.

import Foundation
import Testing
@testable import RecipeBox

@MainActor
private func freshDefaults() -> UserDefaults {
    UserDefaults(suiteName: "BasicTests.\(UUID().uuidString)")!
}

@MainActor
struct UserDefaultsServiceTests {
    
    @Test func valuesRoundTrip() {
        let service = UserDefaultsServiceImpl(userDefaults: freshDefaults())
        service.set(true, forKey: .cookingPresentation)
        #expect(service.bool(forKey: .cookingPresentation))
        service.removeObject(forKey: .cookingPresentation)
        #expect(!service.bool(forKey: .cookingPresentation))
    }
    
    @Test func presentationDefaultsToFullScreenAndRoundTrips() {
        let service = UserDefaultsServiceImpl(userDefaults: freshDefaults())
        #expect(CookingPresentation.saved(in: service) == .fullScreen)
        for choice in CookingPresentation.allCases {
            choice.save(to: service)
            #expect(CookingPresentation.saved(in: service) == choice)
        }
    }
    
    @Test func anUnknownSavedPresentationFallsBackToTheDefault() {
        let service = UserDefaultsServiceImpl(userDefaults: freshDefaults())
        service.set("sideways", forKey: .cookingPresentation)
        #expect(CookingPresentation.saved(in: service) == CookingPresentation.defaultValue)
    }
    
    @Test func theFailureFlagIsInMemoryAndOffByDefault() {
        let defaults = freshDefaults()
        let service = UserDefaultsServiceImpl(userDefaults: defaults)
        #expect(!service.bool(forKey: .simulateLoadFailure))
        service.set(true, forKey: .simulateLoadFailure)
        #expect(service.bool(forKey: .simulateLoadFailure))
        // A new service (a new launch) starts off again, and nothing was written to disk.
        #expect(!UserDefaultsServiceImpl(userDefaults: defaults).bool(forKey: .simulateLoadFailure))
        #expect(defaults.object(forKey: UserDefaultKeys.simulateLoadFailure.rawValue) == nil)
    }
}

@MainActor
struct FakeUserDefaultsServiceTests {
    
    @Test func theContainerProvidesTheFake() {
        let container = InjectableContainer()
        container.store(FakeUserDefaultsService() as UserDefaultsServiceProtocol)
        
        let service = container.resolve(UserDefaultsServiceProtocol.self)
        service.set(true, forKey: .cookingPresentation)
        
        #expect(container.resolve(UserDefaultsServiceProtocol.self).bool(forKey: .cookingPresentation))
    }
}

@MainActor
struct ContainerTests {
    
    @Test func registerAllProvidesEverythingTheAppResolves() {
        let container = InjectableContainer()
        InjectableContainer.withContainer(container) {
            container.registerAll(defaults: freshDefaults())
        }
        #expect(container.isRegistered(UserDefaultsServiceProtocol.self))
        #expect(container.isRegistered(AppModel.self))
        #expect(container.isRegistered(AppDataStore.self))
        #expect(container.isRegistered(RecipeServiceProtocol.self))
        #expect(container.isRegistered(AppCoordinator.self))
    }
    
    @Test func theCoordinatorStartsOnHome() {
        let container = InjectableContainer.makePreview(defaults: freshDefaults())
        InjectableContainer.withContainer(container) {
            let coordinator = AppCoordinator()
            #expect(coordinator.root == .home)
            #expect(coordinator.createViewModel(for: .home) is HomeViewModel<AppCoordinator.ScreenId>)
        }
    }
}

struct AppErrorTests {
    
    @Test func commonErrorsMapToAppError() {
        #expect(AppError.map(URLError(.notConnectedToInternet)) == .offline)
        #expect(AppError.map(URLError(.timedOut)) == .timeout)
        #expect(AppError.map(CancellationError()) == .cancelled)
        #expect(AppError.map(AppError.validation("Enter a name")) == .validation("Enter a name"))
    }
    
    @Test func loadStateCapturesSuccessAndFailure() async {
        let loaded = await LoadState<Int>.capture { 42 }
        #expect(loaded == .loaded(42))
        let failed = await LoadState<Int>.capture { throw URLError(.notConnectedToInternet) }
        #expect(failed == .failed(.offline))
    }
}
