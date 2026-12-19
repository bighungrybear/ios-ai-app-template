//
//  CoordinatorView.swift
//  BasicTemplate
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

/// Root view that sets up navigation stack and coordinator environment
struct CoordinatorView<Coordinator: CoordinatorProtocol>: View {
    var coordinator: Coordinator
    /// Local state holding reference to coordinator's observable path
    @State var observablePath: ObservablePath<Coordinator.ScreenId>
    
    init(coordinator: Coordinator) {
        self.coordinator = coordinator
        // Initialize with coordinator's observable path (same instance)
        self._observablePath = State(wrappedValue: coordinator.observablePath)
    }
    
    var body: some View {
        NavigationStack(path: $observablePath.pathIdStack) {
            // Root view - shows the current screen based on path.last
            // The path array is the single source of truth for navigation state
            coordinator.buildView(viewModel: observablePath.rootViewModel)
                .navigationDestination(for: String.self) { pathItem in
                    coordinator.buildPathDestinationScreen(for: pathItem)
                }
                .sheet(item: $observablePath.sheet) { _ in
                    coordinator.buildSheet()
                }
                .fullScreenCover(item: $observablePath.fullCover) { _ in
                    coordinator.buildFullCover()
                }
        }
        // Make coordinator available to all child views via environment
        .environment(\.coordinator, coordinator)
    }
}

#Preview {
    let _ = InjectableContainer.preparePreview()
    return CoordinatorView(coordinator: AppCoordinator(root: .home))
}
