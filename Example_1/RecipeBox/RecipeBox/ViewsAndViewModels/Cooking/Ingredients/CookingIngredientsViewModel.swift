//
//  CookingIngredientsViewModel.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// The ingredient list, to look something up during a step.

import SwiftUI
import Combine

@Observable
final class CookingIngredientsViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    
    // MARK: - Event
    
    enum Event {
        case closed
    }
    
    // MARK: - Properties
    
    let screenId: ScreenId
    let recipe: Recipe
    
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
    
    func close() {
        eventSubject.send(.closed)
    }
}
