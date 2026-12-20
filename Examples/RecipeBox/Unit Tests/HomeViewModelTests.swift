//
//  HomeViewModelTests.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// Home tests pass their dependencies to the initializer, so they never swap
// `InjectableContainer.current` and are safe to run in parallel with other suites.

import Foundation
import Combine
import Testing
@testable import RecipeBox

/// A service whose calls finish only when the test says so, to control the order of results.
@MainActor
private final class ScriptedRecipeService: RecipeServiceProtocol {
    private var pending: [CheckedContinuation<[RecipeCategory], Error>] = []
    private(set) var callCount = 0
    
    func categories() async throws -> [RecipeCategory] {
        callCount += 1
        return try await withCheckedThrowingContinuation { pending.append($0) }
    }
    
    /// Waits until `count` calls are waiting.
    func waitForCalls(_ count: Int) async {
        while pending.count < count { await Task.yield() }
    }
    
    func finish(call index: Int, with result: Result<[RecipeCategory], Error>) {
        pending[index].resume(with: result)
    }
}

@MainActor
struct HomeViewModelTests {
    
    private typealias ViewModel = HomeViewModel<AppCoordinator.ScreenId>
    
    private func makeViewModel(
        service: RecipeServiceProtocol? = nil,
        defaults: FakeUserDefaultsService? = nil
    ) -> (ViewModel, FakeUserDefaultsService) {
        let defaults = defaults ?? FakeUserDefaultsService()
        let service = service ?? InMemoryRecipeService(delay: .zero, defaults: defaults)
        return (ViewModel(screenId: .home, recipeService: service, defaults: defaults), defaults)
    }
    
    @Test func loadingEndsLoadedWithThreeFiveAndOneRecipes() async {
        let (viewModel, _) = makeViewModel()
        #expect(viewModel.state == .idle)
        viewModel.loadIfNeeded()
        #expect(viewModel.state.isLoading)
        await viewModel.waitForLoad()
        let counts = viewModel.state.value?.map(\.recipes.count)
        #expect(counts == [3, 5, 1])
    }
    
    @Test func loadIfNeededDoesNotReloadOnceLoaded() async {
        let service = ScriptedRecipeService()
        let (viewModel, _) = makeViewModel(service: service)
        viewModel.loadIfNeeded()
        viewModel.loadIfNeeded() // for example the view appearing twice
        await service.waitForCalls(1)
        service.finish(call: 0, with: .success(InMemoryRecipeService.sampleCategories))
        await viewModel.waitForLoad()
        viewModel.loadIfNeeded() // coming back from a pushed screen
        #expect(service.callCount == 1)
        #expect(viewModel.state.value != nil)
    }
    
    #if DEBUG
    @Test func theFailureFlagGivesFailedAndRetryRecovers() async {
        let defaults = FakeUserDefaultsService()
        defaults.set(true, forKey: .simulateLoadFailure)
        let (viewModel, _) = makeViewModel(defaults: defaults)
        #expect(viewModel.simulateLoadFailure)
        viewModel.loadIfNeeded()
        await viewModel.waitForLoad()
        #expect(viewModel.state.error != nil)
        
        // The flag is turned off elsewhere (the service reads the defaults), then Retry.
        defaults.set(false, forKey: .simulateLoadFailure)
        viewModel.reload()
        await viewModel.waitForLoad()
        #expect(viewModel.state.value?.count == 3)
    }
    
    @Test func changingTheToggleSavesTheFlagAndReloads() async {
        let (viewModel, defaults) = makeViewModel()
        viewModel.loadIfNeeded()
        await viewModel.waitForLoad()
        #expect(viewModel.state.value != nil)
        
        viewModel.simulateLoadFailure = true
        #expect(defaults.bool(forKey: .simulateLoadFailure))
        #expect(viewModel.state.isLoading)
        await viewModel.waitForLoad()
        #expect(viewModel.state.error != nil)
        
        viewModel.simulateLoadFailure = false
        await viewModel.waitForLoad()
        #expect(viewModel.state.value?.count == 3)
    }
    #endif
    
    @Test func anOlderLoadNeverOverwritesANewerOne() async {
        let service = ScriptedRecipeService()
        let (viewModel, _) = makeViewModel(service: service)
        viewModel.loadIfNeeded()
        await service.waitForCalls(1)
        viewModel.reload() // Retry while the first load is still running
        await service.waitForCalls(2)
        
        // The newer load finishes first, then the older one finishes with a different result.
        service.finish(call: 1, with: .success(InMemoryRecipeService.sampleCategories))
        await viewModel.waitForLoad()
        service.finish(call: 0, with: .failure(AppError.offline))
        for _ in 0..<20 { await Task.yield() }
        #expect(viewModel.state.value?.count == 3)
    }
    
    @Test func anOlderFailureDoesNotReplaceTheLoadingStateOfANewerLoad() async {
        let service = ScriptedRecipeService()
        let (viewModel, _) = makeViewModel(service: service)
        viewModel.loadIfNeeded()
        await service.waitForCalls(1)
        viewModel.reload()
        await service.waitForCalls(2)
        service.finish(call: 0, with: .failure(AppError.offline))
        for _ in 0..<20 { await Task.yield() }
        #expect(viewModel.state.isLoading)
        service.finish(call: 1, with: .success(InMemoryRecipeService.sampleCategories))
        await viewModel.waitForLoad()
        #expect(viewModel.state.value?.count == 3)
    }
    
    @Test func theChosenPresentationIsSavedAndRestored() {
        let defaults = FakeUserDefaultsService()
        let (viewModel, _) = makeViewModel(defaults: defaults)
        #expect(viewModel.cookingPresentation == .fullScreen)
        viewModel.cookingPresentation = .overlay
        #expect(CookingPresentation.saved(in: defaults) == .overlay)
        let (second, _) = makeViewModel(defaults: defaults)
        #expect(second.cookingPresentation == .overlay)
    }
    
    @Test func openingARecipeSendsAnEvent() async throws {
        let (viewModel, _) = makeViewModel()
        var received: [Recipe] = []
        let cancellable = viewModel.eventPublisher.sink { event in
            if case .openRecipe(let recipe) = event { received.append(recipe) }
        }
        let recipe = try #require(InMemoryRecipeService.sampleCategories.first?.recipes.first)
        viewModel.openRecipe(recipe)
        #expect(received == [recipe])
        cancellable.cancel()
    }
    
    @Test func theDefaultInitializerResolvesFromTheContainer() {
        let container = InjectableContainer.makePreview(
            defaults: UserDefaults(suiteName: "HomeViewModelTests.\(UUID().uuidString)")!
        )
        // Synchronous swap: nothing awaits while `current` is replaced.
        let viewModel = InjectableContainer.withContainer(container) {
            ViewModel(screenId: .home)
        }
        #expect(viewModel.state == .idle)
    }
}
