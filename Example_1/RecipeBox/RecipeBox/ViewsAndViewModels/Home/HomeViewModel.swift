//
//  HomeViewModel.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// The root screen: the recipe list, grouped by category.

import SwiftUI
import Combine

@Observable
final class HomeViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    
    /// What this screen asks its coordinator to do.
    enum Event {
        case openRecipe(Recipe)
    }
    
    // MARK: - Properties
    
    let screenId: ScreenId
    
    var eventSubject = PassthroughSubject<Event, Never>()
    var cancellables = Set<AnyCancellable>()
    
    /// The recipe list, or nil until it has loaded. `loadIfNeeded()` fills it.
    private(set) var categories: [RecipeCategory]?
    
    /// How the cooking flow opens. Changing it saves the choice.
    var cookingPresentation: CookingPresentation {
        didSet {
            guard cookingPresentation != oldValue else { return }
            cookingPresentation.save(to: defaults)
        }
    }
    
    // Dependencies are taken once, in init, so no `await` ever reads the container.
    @ObservationIgnored private let recipeService: RecipeServiceProtocol
    @ObservationIgnored private let defaults: UserDefaultsServiceProtocol
    
    /// The load, or nil before it has started.
    @ObservationIgnored private var loadTask: Task<Void, Never>?
    
    // MARK: - Init
    
    /// - Parameters:
    ///   - recipeService: Tests pass a fake; nil resolves it from `InjectableContainer.current`.
    ///   - defaults: Tests pass a fake; nil resolves it from `InjectableContainer.current`.
    init(screenId: ScreenId,
         recipeService: RecipeServiceProtocol? = nil,
         defaults: UserDefaultsServiceProtocol? = nil) {
        let container = InjectableContainer.current
        let defaults = defaults ?? container.resolve(UserDefaultsServiceProtocol.self)
        self.screenId = screenId
        self.recipeService = recipeService ?? container.resolve(RecipeServiceProtocol.self)
        self.defaults = defaults
        self.cookingPresentation = CookingPresentation.saved(in: defaults)
    }
    
    // MARK: - Loading
    
    /// Loads the recipes. Does nothing once a load has started, so coming back from a
    /// pushed screen does not reload.
    func loadIfNeeded() {
        guard loadTask == nil else { return }
        loadTask = Task { categories = await recipeService.categories() }
    }
    
    /// Waits for the load to finish. For tests.
    func waitForLoad() async {
        await loadTask?.value
    }
    
    // MARK: - Actions
    
    func openRecipe(_ recipe: Recipe) {
        eventSubject.send(.openRecipe(recipe))
    }
}
