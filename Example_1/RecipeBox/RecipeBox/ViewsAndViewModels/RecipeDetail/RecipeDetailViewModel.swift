//
//  RecipeDetailViewModel.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// The recipe detail screen: shows one recipe and starts or resumes cooking.

import SwiftUI
import Combine

@Observable
final class RecipeDetailViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    
    enum Event {
        /// Start cooking, or resume when progress is saved.
        case startCooking(Recipe)
    }
    
    // MARK: - Properties
    
    let screenId: ScreenId
    let recipe: Recipe
    
    var eventSubject = PassthroughSubject<Event, Never>()
    var cancellables = Set<AnyCancellable>()
    
    /// The store this screen was created with; kept so it cannot change underneath us.
    private let store: AppDataStore
    
    /// True when the recipe has saved progress. Reads the observable store, so views update.
    var hasProgress: Bool {
        store.cookingProgress[recipe.id] != nil
    }
    
    var buttonTitle: String {
        hasProgress ? "Resume cooking" : "Start cooking"
    }
    
    // MARK: - Init
    
    init(screenId: ScreenId, recipe: Recipe, store: AppDataStore? = nil) {
        self.screenId = screenId
        self.recipe = recipe
        self.store = store ?? InjectableContainer.current.resolve(AppDataStore.self)
    }
    
    // MARK: - Actions
    
    func startCookingTapped() {
        eventSubject.send(.startCooking(recipe))
    }
}
