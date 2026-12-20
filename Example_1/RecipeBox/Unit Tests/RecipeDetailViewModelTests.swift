//
//  RecipeDetailViewModelTests.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation
import Combine
import Testing
@testable import RecipeBox

private enum TestScreenId: String, ScreenIdentifiable {
    case detail
}

@MainActor
struct RecipeDetailViewModelTests {
    
    private let recipe = Recipe(
        id: "r1", name: "Test", summary: "S", servings: 1, prepMinutes: 1, cookMinutes: 2,
        difficulty: .easy, ingredients: [], steps: []
    )
    
    private func makeViewModel(store: AppDataStore) -> RecipeDetailViewModel<TestScreenId> {
        RecipeDetailViewModel(screenId: .detail, recipe: recipe, store: store)
    }
    
    @Test func buttonSaysStartWithoutProgress() {
        let viewModel = makeViewModel(store: AppDataStore())
        #expect(viewModel.buttonTitle == "Start cooking")
        #expect(!viewModel.hasProgress)
    }
    
    @Test func buttonSaysResumeWhenProgressExists() {
        let store = AppDataStore()
        store.cookingProgress[recipe.id] = 2
        let viewModel = makeViewModel(store: store)
        #expect(viewModel.buttonTitle == "Resume cooking")
    }
    
    @Test func progressForAnotherRecipeDoesNotCount() {
        let store = AppDataStore()
        store.cookingProgress["other"] = 1
        #expect(makeViewModel(store: store).buttonTitle == "Start cooking")
    }
    
    @Test func buttonFollowsProgressChanges() {
        let store = AppDataStore()
        let viewModel = makeViewModel(store: store)
        store.cookingProgress[recipe.id] = 0
        #expect(viewModel.buttonTitle == "Resume cooking")
        store.cookingProgress[recipe.id] = nil
        #expect(viewModel.buttonTitle == "Start cooking")
    }
    
    @Test func tappingSendsStartCooking() {
        let viewModel = makeViewModel(store: AppDataStore())
        var received: [RecipeDetailViewModel<TestScreenId>.Event] = []
        let cancellable = viewModel.eventPublisher.sink { received.append($0) }
        viewModel.startCookingTapped()
        #expect(received.count == 1)
        if case .startCooking(let sent) = received.first {
            #expect(sent == recipe)
        } else {
            Issue.record("Expected .startCooking")
        }
        cancellable.cancel()
    }
}
