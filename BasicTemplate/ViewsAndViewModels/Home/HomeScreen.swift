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
        List {
            Section {
                LabeledContent("Counter", value: "\(viewModel.counter)")
                Button("Add one") {
                    viewModel.increment()
                }
                Button("Reset", role: .destructive) {
                    viewModel.reset()
                }
                .disabled(viewModel.counter == 0)
            } header: {
                Text("Shared data")
            } footer: {
                Text("Kept in AppDataStore while the app runs. Lost when the app quits.")
            }
            
            Section {
                Toggle("Has seen welcome", isOn: Binding(
                    get: { viewModel.hasSeenWelcome },
                    set: { viewModel.setHasSeenWelcome($0) }
                ))
            } header: {
                Text("Saved setting")
            } footer: {
                Text("Saved with UserDefaultsService. Still set after you relaunch the app.")
            }
        }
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
