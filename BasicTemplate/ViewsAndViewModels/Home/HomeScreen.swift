//
//  HomeScreen.swift
//  BasicTemplate
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// The root screen.

import SwiftUI

struct HomeScreen<ScreenId: ScreenIdentifiable>: ScreenView {
    typealias ViewModelType = HomeViewModel<ScreenId>
    
    @State private var viewModel: HomeViewModel<ScreenId>
    
    var body: some View {
        // Replace this placeholder with your app's first screen.
        Text("Template ready. To generate the sample app, see Example_1/ in the repository.")
            .multilineTextAlignment(.center)
            .foregroundStyle(.secondary)
            .padding()
            .navigationTitle("Home")
    }
    
    init(viewModel: HomeViewModel<ScreenId>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
}

#Preview {
    let _ = InjectableContainer.preparePreview()
    return NavigationStack {
        HomeScreen<AppCoordinator.ScreenId>(
            viewModel: HomeViewModel<AppCoordinator.ScreenId>(screenId: .home)
        )
    }
}
