//
//  CookingFinishedViewModel.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// The last cooking screen.

import SwiftUI
import Combine

@Observable
final class CookingFinishedViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    
    // MARK: - Event
    
    enum Event {
        case done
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
    
    func done() {
        eventSubject.send(.done)
    }
    
    func close() {
        eventSubject.send(.closed)
    }
}
