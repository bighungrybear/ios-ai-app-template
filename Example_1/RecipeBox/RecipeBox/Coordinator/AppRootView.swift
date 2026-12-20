//
//  AppRootView.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

/// The app's root view: the main navigation stack, with the overlay card above it.
///
/// The overlay is outside `CoordinatorView`, so a flow with its own `NavigationStack` can be shown
/// in it: SwiftUI does not support a NavigationStack inside another one.
struct AppRootView: View {
    let coordinator: AppCoordinator
    
    var body: some View {
        CoordinatorView(coordinator: coordinator)
            .overlay {
                overlay
            }
    }
    
    private var overlay: some View {
        // The background and the card are separate views, so each has its own transition
        ZStack {
            if let viewModel = coordinator.overlay.viewModel {
                // Dims the screens behind the card and takes the touches meant for them.
                // A tap here does not close the overlay: only the coordinator does, so a flow
                // always ends with one of its own events
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .accessibilityHidden(true)
                    .transition(.opacity)
                
                card(for: viewModel)
                    .id(coordinator.overlay.presentationId)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    // Stay above the background while animating out
                    .zIndex(1)
            }
        }
    }
    
    private func card(for viewModel: any ScreenViewModel) -> some View {
        let shape = RoundedRectangle(cornerRadius: 24)
        
        return coordinator.buildView(viewModel: viewModel)
            // Sheets and full screen covers get this from CoordinatorView
            .environment(\.coordinator, coordinator)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.background)
            .clipShape(shape)
            // In Dark Mode the card and the screens behind it are both black: the border shows its edge
            .overlay {
                shape.strokeBorder(.tertiary)
            }
            .shadow(radius: 16)
            .padding(.horizontal, 20)
            .padding(.vertical, 32)
            // VoiceOver reaches only the card, not the screens behind it
            .accessibilityElement(children: .contain)
            .accessibilityAddTraits(.isModal)
    }
}

#Preview("Overlay") {
    let _ = InjectableContainer.preparePreview()
    let coordinator = AppCoordinator(root: .home)
    let _ = coordinator.presentOverlay(HomeViewModel<AppCoordinator.ScreenId>(screenId: .home))
    return AppRootView(coordinator: coordinator)
}
