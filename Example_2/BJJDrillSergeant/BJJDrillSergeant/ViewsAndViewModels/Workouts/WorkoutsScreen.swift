//
//  WorkoutsScreen.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

struct WorkoutsScreen<ScreenId: ScreenIdentifiable>: ScreenView {
    typealias ViewModelType = WorkoutsViewModel<ScreenId>
    
    @State private var viewModel: WorkoutsViewModel<ScreenId>
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                TabHeader(
                    title: "Workouts",
                    subtitle: nil,
                    onSearch: viewModel.openSearch,
                    onProfile: viewModel.openProfile
                )
                FilterChips(viewModel.levels, selection: Bindable(viewModel).level)
                    .padding(.horizontal, Layout.sideMargin)
                ForEach(viewModel.workouts) { workout in
                    WorkoutCard(
                        item: .builtIn(workout),
                        calories: viewModel.calories(for: workout),
                        isFavorite: viewModel.isFavorite(workout),
                        onOpen: { viewModel.openWorkout(.builtIn(workout)) },
                        onToggleFavorite: { viewModel.toggleFavorite(workout) }
                    )
                    .padding(.horizontal, Layout.sideMargin)
                }
            }
            .padding(.bottom, 24)
        }
        .screenBackground()
    }
    
    init(viewModel: WorkoutsViewModel<ScreenId>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
}

#Preview {
    let _ = InjectableContainer.preparePreview()
    return NavigationStack {
        WorkoutsScreen<AppCoordinator.ScreenId>(
            viewModel: WorkoutsViewModel(screenId: .workouts)
        )
    }
}
