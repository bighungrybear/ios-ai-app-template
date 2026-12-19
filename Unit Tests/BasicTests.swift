//
//  BasicTests.swift
//  BasicTemplate
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// Arrange, act, assert. Each test gets its own UserDefaults suite so tests run in
// parallel without touching each other or the app's real settings.

import Foundation
import Testing
@testable import BasicTemplate

@MainActor
private func freshDefaults() -> UserDefaults {
    UserDefaults(suiteName: "BasicTests.\(UUID().uuidString)")!
}

@MainActor
struct HomeViewModelTests {
    
    private typealias ScreenId = AppCoordinator.ScreenId
    
    @Test func incrementChangesTheSharedStore() {
        let container = InjectableContainer.makePreview(defaults: freshDefaults())
        InjectableContainer.withContainer(container) {
            let viewModel = HomeViewModel<ScreenId>(screenId: .home)
            
            viewModel.increment()
            viewModel.increment()
            
            #expect(viewModel.counter == 2)
            #expect(container.resolve(AppDataStore.self).counter == 2)
            
            viewModel.reset()
            #expect(viewModel.counter == 0)
        }
    }
    
    @Test func theSettingIsSavedAndReadBack() {
        let defaults = freshDefaults()
        let container = InjectableContainer.makePreview(defaults: defaults)
        InjectableContainer.withContainer(container) {
            let viewModel = HomeViewModel<ScreenId>(screenId: .home)
            #expect(!viewModel.hasSeenWelcome)
            
            viewModel.setHasSeenWelcome(true)
            
            // A new view model (as after a relaunch) reads the saved value
            let next = HomeViewModel<ScreenId>(screenId: .home)
            #expect(next.hasSeenWelcome)
            #expect(defaults.bool(forKey: UserDefaultKeys.hasSeenWelcome.rawValue))
        }
    }
}

@MainActor
struct UserDefaultsServiceTests {
    
    @Test func valuesRoundTrip() {
        let service = UserDefaultsServiceImpl(userDefaults: freshDefaults())
        service.set(true, forKey: .hasSeenWelcome)
        #expect(service.bool(forKey: .hasSeenWelcome))
        service.removeObject(forKey: .hasSeenWelcome)
        #expect(!service.bool(forKey: .hasSeenWelcome))
    }
}

@MainActor
struct FakeUserDefaultsServiceTests {
    
    @Test func homeWorksWithTheFake() {
        let container = InjectableContainer()
        container.store(FakeUserDefaultsService() as UserDefaultsServiceProtocol)
        container.store(AppDataStore())
        InjectableContainer.withContainer(container) {
            let viewModel = HomeViewModel<AppCoordinator.ScreenId>(screenId: .home)
            viewModel.setHasSeenWelcome(true)
            #expect(HomeViewModel<AppCoordinator.ScreenId>(screenId: .home).hasSeenWelcome)
        }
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
