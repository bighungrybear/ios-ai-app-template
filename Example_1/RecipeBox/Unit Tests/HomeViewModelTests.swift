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

/// A service that counts its calls.
@MainActor
private final class CountingRecipeService: RecipeServiceProtocol {
    private(set) var callCount = 0
    
    func categories() async -> [RecipeCategory] {
        callCount += 1
        return InMemoryRecipeService.sampleCategories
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
        let service = service ?? InMemoryRecipeService(delay: .zero)
        return (ViewModel(screenId: .home, recipeService: service, defaults: defaults), defaults)
    }
    
    @Test func loadingGivesThreeFiveAndOneRecipes() async {
        let (viewModel, _) = makeViewModel()
        #expect(viewModel.categories == nil)
        viewModel.loadIfNeeded()
        await viewModel.waitForLoad()
        let counts = viewModel.categories?.map(\.recipes.count)
        #expect(counts == [3, 5, 1])
    }
    
    @Test func loadIfNeededLoadsOnlyOnce() async {
        let service = CountingRecipeService()
        let (viewModel, _) = makeViewModel(service: service)
        viewModel.loadIfNeeded()
        viewModel.loadIfNeeded() // for example the view appearing twice
        await viewModel.waitForLoad()
        viewModel.loadIfNeeded() // coming back from a pushed screen
        await viewModel.waitForLoad()
        #expect(service.callCount == 1)
        #expect(viewModel.categories != nil)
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
        #expect(viewModel.categories == nil)
    }
}
