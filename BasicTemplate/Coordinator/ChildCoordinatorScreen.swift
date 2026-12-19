//
//  ChildCoordinatorScreen.swift
//  BasicTemplate
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

/// Shows a child coordinator's screens in their own navigation stack.
///
/// The parent registers it in buildView like any other screen:
///   case .myFlow:
///       ChildCoordinatorScreen<ScreenId, MyFlowCoordinator>.from(viewModel: viewModel)
struct ChildCoordinatorScreen<ScreenId: ScreenIdentifiable, Child: ChildCoordinatorProtocol>: ScreenView {
    typealias ViewModelType = ChildCoordinatorViewModel<ScreenId, Child>
    
    @State private var viewModel: ChildCoordinatorViewModel<ScreenId, Child>
    
    var body: some View {
        // The same root view the app uses, driven by the child's ObservablePath.
        // Views inside the flow get the child from @Environment(\.coordinator).
        // Present this screen as a sheet or full screen cover, never push it:
        // SwiftUI does not support a NavigationStack inside another one
        CoordinatorView(coordinator: viewModel.child)
    }
    
    init(viewModel: ChildCoordinatorViewModel<ScreenId, Child>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
}
