//
//  CookingCoordinator.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation
import SwiftUI
import Combine

/// Child coordinator for cooking one recipe: prepare, then one screen per step, then finished.
///
/// It does not know how its parent shows it. It only reports `.finished` or `.closed`, and the
/// parent removes it.
///
/// Progress is the step on top of the stack, written to `AppDataStore` on every stack change. So it
/// is right however the user moves (the buttons here, the navigation bar's Back, the edge swipe)
/// and however the flow ends, even when its parent removes it without an event.
final class CookingCoordinator<ParentScreenId: ScreenIdentifiable>: ChildCoordinatorProtocol {
    
    // MARK: Type
    
    enum ScreenId: String, ScreenIdentifiable {
        /// The root screen
        case prepare
        /// One step. On the stack once for every step reached
        case step
        case ingredients
        case finished
    }
    
    /// What the flow tells its parent
    enum Event {
        /// The user cooked the whole recipe
        case finished
        /// The user left; the recipe can be resumed if it has saved progress
        case closed
    }
    
    // MARK: Properties
    
    /// The flow's case in the parent's ScreenId enum - REQUIRED by ScreenViewModel protocol
    let screenId: ParentScreenId
    
    let observablePath: ObservablePath<ScreenId>
    let eventSubject = PassthroughSubject<Event, Never>()
    var cancellables = Set<AnyCancellable>()
    
    private let recipe: Recipe
    private let store: AppDataStore
    private let now: () -> Date
    
    /// Step index to timer. They are kept here, not in the step screens, so a timer keeps its time
    /// while the user is on another step. They are discarded when the flow is closed or
    /// finished, since they live on the coordinator
    private var timers: [Int: CookingTimer] = [:]
    
    /// The step on screen, or `nil` on the prepare and finished screens
    private var currentStepIndex: Int? {
        (observablePath.viewModelStack.last as? CookingStepViewModel<ScreenId>)?.stepIndex
    }
    
    // MARK: Lifecycle
    
    /// - Parameters:
    ///   - screenId: The flow's case in the parent's ScreenId enum.
    ///   - recipe: The recipe to cook. The flow opens on its saved step, if there is one.
    ///   - store: Where progress is saved.
    ///   - now: The clock the timers read. Tests pass their own.
    init(
        screenId: ParentScreenId,
        recipe: Recipe,
        store: AppDataStore = InjectableContainer.current.resolve(AppDataStore.self),
        now: @escaping () -> Date = { Date() }
    ) {
        let path = CookingPath<ParentScreenId>()
        self.screenId = screenId
        self.observablePath = path
        self.recipe = recipe
        self.store = store
        self.now = now
        
        path.rootViewModelCreate = { [weak self] in
            return self?.createViewModel(for: .prepare)
        }
        restoreSavedStep()
        path.onChange = { [weak self] in
            self?.saveProgress()
        }
    }
    
    // MARK: Methods
    
    @ViewBuilder
    func buildView(viewModel: (any ScreenViewModel)?) -> some View {
        switch viewModel?.screenId as? ScreenId {
        case .prepare:
            CookingPrepareScreen<ScreenId>.from(viewModel: viewModel)
        case .step:
            CookingStepScreen<ScreenId>.from(viewModel: viewModel)
        case .ingredients:
            CookingIngredientsScreen<ScreenId>.from(viewModel: viewModel)
        case .finished:
            CookingFinishedScreen<ScreenId>.from(viewModel: viewModel)
        default:
            EmptyView()
        }
    }
    
    // MARK: Progress
    
    /// Puts every step up to the saved one on the stack, so Back works. There is no animation:
    /// the flow opens on the saved step
    private func restoreSavedStep() {
        guard let savedIndex = store.cookingProgress[recipe.id] else { return }
        guard recipe.steps.indices.contains(savedIndex) else {
            // Not a step of this recipe, so there is nothing to resume: start from the beginning
            store.cookingProgress[recipe.id] = nil
            return
        }
        for index in 0...savedIndex {
            observablePath.append(createStepViewModel(at: index))
        }
    }
    
    /// On a step, its index. On prepare (not started) and finished there is nothing to resume,
    /// so no key
    private func saveProgress() {
        let progress = currentStepIndex
        if store.cookingProgress[recipe.id] != progress {
            store.cookingProgress[recipe.id] = progress
        }
    }
    
    // MARK: Navigation
    
    /// Show the step at `index`, or the finished screen after the last one
    private func showStep(at index: Int) {
        if recipe.steps.indices.contains(index) {
            push(createStepViewModel(at: index))
        } else {
            navigate(to: .finished)
        }
    }
}

// MARK: ViewModel Factory
extension CookingCoordinator {
    
    func createViewModel(for destination: ScreenId) -> (any ScreenViewModel)? {
        switch destination {
        case .prepare:
            return createPrepareViewModel()
        case .step:
            // A step needs its index: use showStep(at:)
            return nil
        case .ingredients:
            return createIngredientsViewModel()
        case .finished:
            return createFinishedViewModel()
        }
    }
    
    // MARK: - ViewModel Factory Methods
    
    private func createPrepareViewModel() -> CookingPrepareViewModel<ScreenId> {
        var viewModel = CookingPrepareViewModel<ScreenId>(screenId: .prepare, recipe: recipe)
        
        subscribeToViewModelEvents(&viewModel) { [weak self] event in
            guard let self else { return }
            switch event {
            case .begin:
                // A second tap during the push animation must not push the step twice
                guard observablePath.viewModelStack.isEmpty else { return }
                showStep(at: 0)
            case .closed:
                eventSubject.send(.closed)
            }
        }
        
        return viewModel
    }
    
    private func createStepViewModel(at index: Int) -> CookingStepViewModel<ScreenId> {
        var viewModel = CookingStepViewModel<ScreenId>(
            screenId: .step,
            recipe: recipe,
            stepIndex: index,
            timer: timer(forStepAt: index)
        )
        
        subscribeToViewModelEvents(&viewModel) { [weak self] event in
            guard let self else { return }
            switch event {
            case .next:
                // A second tap during the animation comes from a step that is no longer on top
                guard currentStepIndex == index else { return }
                showStep(at: index + 1)
            case .back:
                guard currentStepIndex == index else { return }
                navigateBack()
            case .showIngredients:
                presentSheet(to: .ingredients)
            case .closed:
                eventSubject.send(.closed)
            }
        }
        
        return viewModel
    }
    
    private func createIngredientsViewModel() -> CookingIngredientsViewModel<ScreenId> {
        var viewModel = CookingIngredientsViewModel<ScreenId>(screenId: .ingredients, recipe: recipe)
        
        subscribeToViewModelEvents(&viewModel) { [weak self] event in
            switch event {
            case .closed:
                // Back to the step: this closes the ingredients, not the flow
                self?.dismissSheet()
            }
        }
        
        return viewModel
    }
    
    private func createFinishedViewModel() -> CookingFinishedViewModel<ScreenId> {
        var viewModel = CookingFinishedViewModel<ScreenId>(screenId: .finished, recipe: recipe)
        
        subscribeToViewModelEvents(&viewModel) { [weak self] event in
            switch event {
            case .done:
                self?.eventSubject.send(.finished)
            case .closed:
                self?.eventSubject.send(.closed)
            }
        }
        
        return viewModel
    }
    
    /// The step's timer, the same one every time the step is shown. `nil` if the step has none
    private func timer(forStepAt index: Int) -> CookingTimer? {
        if let timer = timers[index] {
            return timer
        }
        guard let seconds = recipe.steps[index].timerSeconds else { return nil }
        let timer = CookingTimer(seconds: seconds, now: now)
        timers[index] = timer
        return timer
    }
}

/// A path that reports its changes.
///
/// The navigation bar's Back button and the edge swipe change `pathIdStack` without calling the
/// coordinator, and this is the one place that sees those changes too. `ObservablePath` has updated
/// `viewModelStack` by the time `onChange` runs.
private final class CookingPath<ParentScreenId: ScreenIdentifiable>: ObservablePath<CookingCoordinator<ParentScreenId>.ScreenId> {
    
    var onChange: (() -> Void)?
    
    override var pathIdStack: [String] {
        didSet {
            onChange?()
        }
    }
}

#Preview("From the start") {
    CoordinatorView(
        coordinator: CookingCoordinator<AppCoordinator.ScreenId>(
            screenId: .cooking,
            recipe: InMemoryRecipeService.sampleCategories[0].recipes[1],
            store: AppDataStore()
        )
    )
}

#Preview("Resumed") {
    let recipe = InMemoryRecipeService.sampleCategories[0].recipes[1]
    let store = AppDataStore()
    let _ = store.cookingProgress[recipe.id] = 3
    return CoordinatorView(coordinator: CookingCoordinator<AppCoordinator.ScreenId>(screenId: .cooking, recipe: recipe, store: store))
}
