//
//  RecipeServiceTests.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation
import Testing
@testable import RecipeBox

@MainActor
struct RecipeServiceTests {
    
    private func makeService(failing: Bool = false) -> InMemoryRecipeService {
        let defaults = FakeUserDefaultsService()
        defaults.set(failing, forKey: .simulateLoadFailure)
        return InMemoryRecipeService(delay: .zero, defaults: defaults)
    }
    
    @Test func returnsThreeCategoriesWithThreeFiveAndOneRecipes() async throws {
        let categories = try await makeService().categories()
        #expect(categories.map(\.name) == ["Breakfast", "Main Dishes", "Desserts"])
        #expect(categories.map { $0.recipes.count } == [3, 5, 1])
    }
    
    @Test func recipesHaveEnoughIngredientsAndSteps() async throws {
        let recipes = try await makeService().categories().flatMap(\.recipes)
        for recipe in recipes {
            #expect((4...10).contains(recipe.ingredients.count), "\(recipe.name) ingredients")
            #expect((3...8).contains(recipe.steps.count), "\(recipe.name) steps")
        }
    }
    
    @Test func idsAreUnique() async throws {
        let recipes = try await makeService().categories().flatMap(\.recipes)
        #expect(Set(recipes.map(\.id)).count == recipes.count)
        let stepIds = recipes.flatMap(\.steps).map(\.id)
        #expect(Set(stepIds).count == stepIds.count)
    }
    
    @Test func totalTimeIsPrepPlusCook() {
        let recipe = Recipe(id: "r", name: "R", summary: "", servings: 1, prepMinutes: 7, cookMinutes: 11,
                            difficulty: .easy, ingredients: [], steps: [])
        #expect(recipe.totalMinutes == 18)
    }
    
    @Test func throwsWhileTheFailureFlagIsOn() async {
        await #expect(throws: AppError.self) {
            _ = try await makeService(failing: true).categories()
        }
    }
    
    @Test func recoversWhenTheFlagIsTurnedOff() async throws {
        let defaults = FakeUserDefaultsService()
        let service = InMemoryRecipeService(delay: .zero, defaults: defaults)
        defaults.set(true, forKey: .simulateLoadFailure)
        await #expect(throws: AppError.self) { _ = try await service.categories() }
        defaults.set(false, forKey: .simulateLoadFailure)
        #expect(try await service.categories().count == 3)
    }
    
    @Test func cookingProgressStartsEmpty() {
        #expect(AppDataStore().cookingProgress.isEmpty)
    }
}
