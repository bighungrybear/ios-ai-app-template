//
//  OverlayTests.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// Presenting a view model in the overlay card, and dismissing it.

import Foundation
import Combine
import Observation
import Testing
@testable import RecipeBox

/// A view model only these tests use. A class, so a test can check it is released
@MainActor
private final class TestViewModel: ScreenViewModel {
    enum Event {
        case finished
    }
    
    let screenId = AppCoordinator.ScreenId.home
    let eventSubject = PassthroughSubject<Event, Never>()
    var cancellables = Set<AnyCancellable>()
}

@MainActor
struct OverlayTests {
    
    private let coordinator = AppCoordinator()
    
    @Test func thereIsNoOverlayAtFirst() {
        #expect(coordinator.overlay.viewModel == nil)
    }
    
    @Test func presentOverlayShowsTheViewModelInTheOverlayOnly() {
        let viewModel = TestViewModel()
        
        coordinator.presentOverlay(viewModel)
        
        #expect(coordinator.overlay.viewModel as? TestViewModel === viewModel)
        #expect(coordinator.observablePath.sheetViewModel == nil)
        #expect(coordinator.observablePath.fullCoverViewModel == nil)
        #expect(coordinator.observablePath.pathIdStack.isEmpty)
    }
    
    @Test func dismissOverlayRemovesAndReleasesTheViewModel() {
        var viewModel: TestViewModel? = TestViewModel()
        weak let released = viewModel
        coordinator.presentOverlay(viewModel!)
        viewModel = nil
        #expect(released != nil)
        
        coordinator.dismissOverlay()
        
        #expect(coordinator.overlay.viewModel == nil)
        #expect(released == nil)
    }
    
    @Test func anEventFromTheViewModelCanDismissTheOverlay() {
        var viewModel = TestViewModel()
        coordinator.subscribeToViewModelEvents(&viewModel) { [weak coordinator] event in
            switch event {
            case .finished:
                coordinator?.dismissOverlay()
            }
        }
        coordinator.presentOverlay(viewModel)
        
        viewModel.eventSubject.send(.finished)
        
        #expect(coordinator.overlay.viewModel == nil)
    }
    
    /// The screen keeps its view model in @State, so only a new identity shows the new one
    @Test func aSecondViewModelReplacesTheFirstWithANewIdentity() {
        let second = TestViewModel()
        coordinator.presentOverlay(TestViewModel())
        let firstId = coordinator.overlay.presentationId
        
        coordinator.presentOverlay(second)
        
        #expect(coordinator.overlay.viewModel as? TestViewModel === second)
        #expect(coordinator.overlay.presentationId != firstId)
    }
    
    /// AppCoordinator is not @Observable: without OverlayState, SwiftUI would not update
    @Test func presentingAndDismissingNotifyObservers() {
        #expect(notifiesObservers { coordinator.presentOverlay(TestViewModel()) })
        #expect(notifiesObservers { coordinator.dismissOverlay() })
    }
    
    /// Whether a view that reads the overlay's view model would update after `change`
    private func notifiesObservers(of change: () -> Void) -> Bool {
        nonisolated(unsafe) var notified = false
        withObservationTracking {
            _ = coordinator.overlay.viewModel
        } onChange: {
            notified = true
        }
        change()
        return notified
    }
}
