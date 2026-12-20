//
//  CookingStepViewModel.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// One step of the recipe.

import SwiftUI
import Combine

@Observable
final class CookingStepViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    
    // MARK: - Event
    
    enum Event {
        case next
        case back
        case showIngredients
        case closed
    }
    
    // MARK: - Properties
    
    let screenId: ScreenId
    let recipe: Recipe
    
    /// Position in `recipe.steps`, from 0
    let stepIndex: Int
    
    /// `nil` when the step has no timer
    let timer: CookingTimer?
    
    var step: RecipeStep {
        recipe.steps[stepIndex]
    }
    
    /// For example "Step 2 of 5"
    var progressText: String {
        "Step \(stepIndex + 1) of \(recipe.steps.count)"
    }
    
    var isLastStep: Bool {
        stepIndex == recipe.steps.count - 1
    }
    
    @ObservationIgnored
    var eventSubject = PassthroughSubject<Event, Never>()
    @ObservationIgnored
    var cancellables = Set<AnyCancellable>()
    
    // MARK: - Init
    
    init(screenId: ScreenId, recipe: Recipe, stepIndex: Int, timer: CookingTimer?) {
        self.screenId = screenId
        self.recipe = recipe
        self.stepIndex = stepIndex
        self.timer = timer
    }
    
    // MARK: - Public API
    
    func next() {
        eventSubject.send(.next)
    }
    
    func back() {
        eventSubject.send(.back)
    }
    
    func showIngredients() {
        eventSubject.send(.showIngredients)
    }
    
    func close() {
        eventSubject.send(.closed)
    }
}
