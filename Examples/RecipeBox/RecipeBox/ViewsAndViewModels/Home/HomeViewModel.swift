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
    
    /// The recipe list. Starts `idle`; `loadIfNeeded()` fills it.
    private(set) var state: LoadState<[RecipeCategory]> = .idle
    
    /// How the cooking flow opens. Changing it saves the choice.
    var cookingPresentation: CookingPresentation {
        didSet {
            guard cookingPresentation != oldValue else { return }
            cookingPresentation.save(to: defaults)
        }
    }
    
    #if DEBUG
    /// Debug builds only: makes the next load fail. Changing it reloads the list.
    var simulateLoadFailure: Bool {
        didSet {
            guard simulateLoadFailure != oldValue else { return }
            defaults.set(simulateLoadFailure, forKey: .simulateLoadFailure)
            reload()
        }
    }
    #endif
    
    // Dependencies are taken once, in init, so no `await` ever reads the container.
    @ObservationIgnored private let recipeService: RecipeServiceProtocol
    @ObservationIgnored private let defaults: UserDefaultsServiceProtocol
    
    /// The running load. Only the load whose number matches `loadCounter` may write `state`.
    @ObservationIgnored private var loadTask: Task<Void, Never>?
    @ObservationIgnored private var loadCounter = 0
    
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
        #if DEBUG
        self.simulateLoadFailure = defaults.bool(forKey: .simulateLoadFailure)
        #endif
    }
    
    // MARK: - Loading
    
    /// Starts the first load. Does nothing once a load has started, so coming back from a
    /// pushed screen does not reload.
    func loadIfNeeded() {
        guard case .idle = state else { return }
        reload()
    }
    
    /// Starts a new load, replacing any load still running. Retry and the debug toggle use it.
    func reload() {
        loadTask?.cancel()
        loadCounter += 1
        let number = loadCounter
        state = .loading
        loadTask = Task { await self.load(number: number) }
    }
    
    /// Waits for the current load to finish. For tests.
    func waitForLoad() async {
        await loadTask?.value
    }
    
    private func load(number: Int) async {
        let service = recipeService
        let result = await LoadState.capture { try await service.categories() }
        // An older load must not overwrite a newer one.
        guard number == loadCounter else { return }
        state = result
    }
    
    // MARK: - Actions
    
    func openRecipe(_ recipe: Recipe) {
        eventSubject.send(.openRecipe(recipe))
    }
}
