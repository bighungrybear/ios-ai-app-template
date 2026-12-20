//
//  ChildCoordinatorScreen.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

/// Shows a child coordinator's screens in their own navigation stack.
///
/// The parent registers it in buildView like any other screen:
///   case .createRoutine:
///       ChildCoordinatorScreen<RoutineFlowCoordinator<ScreenId>>.from(viewModel: viewModel)
struct ChildCoordinatorScreen<Child: ChildCoordinatorProtocol>: ScreenView {
    /// The child coordinator is the ViewModel of this screen
    typealias ViewModelType = Child
    
    @State private var viewModel: Child
    
    var body: some View {
        // The same root view the app uses, driven by the child's ObservablePath.
        // Views inside the flow get the child from @Environment(\.coordinator).
        // Present this screen as a sheet or full screen cover, never push it:
        // SwiftUI does not support a NavigationStack inside another one
        CoordinatorView(coordinator: viewModel)
    }
    
    init(viewModel: Child) {
        self._viewModel = State(wrappedValue: viewModel)
    }
}
