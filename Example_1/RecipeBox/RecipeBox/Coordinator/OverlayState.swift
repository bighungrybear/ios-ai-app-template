//
//  OverlayState.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation

/// The screen shown in the overlay card, if any.
///
/// `AppCoordinator` owns it and is the only one to change it, with `presentOverlay(_:)` and
/// `dismissOverlay()`. `AppRootView` draws it. The state is here, not in `AppCoordinator`, because
/// `AppCoordinator` is not `@Observable`: SwiftUI would not see a property of its own change.
@Observable
final class OverlayState {
    
    // MARK: - Properties
    
    /// The view model being shown. `nil` when there is no overlay
    private(set) var viewModel: (any ScreenViewModel)?
    
    /// Different for every presentation. `AppRootView` uses it as the card's identity, so a new
    /// view model always gets a new screen. (A screen keeps its first view model in `@State`)
    private(set) var presentationId = 0
    
    // MARK: - Public Methods
    
    /// Show a view model, in place of the one being shown, if any
    func present(_ viewModel: any ScreenViewModel) {
        presentationId += 1
        self.viewModel = viewModel
    }
    
    /// Show nothing, and release the view model
    func dismiss() {
        viewModel = nil
    }
}
