//
//  Recipe.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// The recipe data: categories of recipes, each with ingredients and steps.

import Foundation

/// How hard a recipe is to cook.
nonisolated enum Difficulty: String, CaseIterable, Sendable, Hashable {
    case easy, medium, hard
    
    /// Name shown to the user.
    var title: String {
        switch self {
        case .easy: return "Easy"
        case .medium: return "Medium"
        case .hard: return "Hard"
        }
    }
}

/// A group of recipes, such as Breakfast.
nonisolated struct RecipeCategory: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let recipes: [Recipe]
}

/// One recipe. Ids are stable strings, so saved cooking progress can refer to a recipe.
nonisolated struct Recipe: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    /// One-line description.
    let summary: String
    let servings: Int
    let prepMinutes: Int
    let cookMinutes: Int
    let difficulty: Difficulty
    let ingredients: [Ingredient]
    let steps: [RecipeStep]
    
    /// Preparation plus cooking time.
    var totalMinutes: Int { prepMinutes + cookMinutes }
}

/// One ingredient with its amount, for example "Flour" and "200 g".
nonisolated struct Ingredient: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    /// The amount with its unit, for example "2 tbsp".
    let quantity: String
}

/// One instruction, with a timer when the step involves waiting.
nonisolated struct RecipeStep: Identifiable, Hashable, Sendable {
    let id: String
    let instruction: String
    /// Length of the timer in seconds, or nil when the step has none.
    let timerSeconds: Int?
}
