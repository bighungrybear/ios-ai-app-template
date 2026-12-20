//
//  CookingPrepareViewModel.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// The first cooking screen: get the ingredients ready.

import SwiftUI
import Combine

@Observable
final class CookingPrepareViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    
    // MARK: - Event
    
    enum Event {
        case begin
        case closed
    }
    
    // MARK: - Properties
    
    let screenId: ScreenId
    let recipe: Recipe
    
    /// Ids of the ingredients the user ticked
    private(set) var checkedIngredientIds: Set<Ingredient.ID> = []
    
    @ObservationIgnored
    var eventSubject = PassthroughSubject<Event, Never>()
    @ObservationIgnored
    var cancellables = Set<AnyCancellable>()
    
    // MARK: - Init
    
    init(screenId: ScreenId, recipe: Recipe) {
        self.screenId = screenId
        self.recipe = recipe
    }
    
    // MARK: - Public API
    
    func isChecked(_ ingredient: Ingredient) -> Bool {
        checkedIngredientIds.contains(ingredient.id)
    }
    
    func toggle(_ ingredient: Ingredient) {
        if checkedIngredientIds.remove(ingredient.id) == nil {
            checkedIngredientIds.insert(ingredient.id)
        }
    }
    
    func begin() {
        eventSubject.send(.begin)
    }
    
    func close() {
        eventSubject.send(.closed)
    }
}
