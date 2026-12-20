//
//  RoutinesScreen.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

struct RoutinesScreen<ScreenId: ScreenIdentifiable>: ScreenView {
    typealias ViewModelType = RoutinesViewModel<ScreenId>
    
    @State private var viewModel: RoutinesViewModel<ScreenId>
    
    var body: some View {
        VStack(spacing: 0) {
            TabHeader(
                title: "Routines",
                subtitle: nil,
                onSearch: viewModel.openSearch,
                onProfile: viewModel.openProfile
            )
            GeometryReader { geometry in
                ScrollView {
                    if viewModel.routines.isEmpty {
                        EmptyMessage(
                            "You have no routines yet. Make one from the exercises you like.",
                            systemImage: "list.bullet.rectangle"
                        )
                        .frame(maxWidth: .infinity, minHeight: geometry.size.height)
                    } else {
                        LazyVStack(spacing: Layout.cardSpacing) {
                            ForEach(viewModel.routines) { routine in
                                card(for: routine)
                            }
                        }
                        .padding(.horizontal, Layout.sideMargin)
                        .padding(.vertical, Layout.cardSpacing)
                    }
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 8) {
                Button("Create routine") { viewModel.createRoutine() }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("routine.create")
            }
            .padding(.horizontal, Layout.sideMargin)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(Color.appBackground)
        }
        .screenBackground()
        .alert(
            "Delete \(viewModel.routineToDelete?.name ?? "")?",
            isPresented: $viewModel.isAskingToDelete,
            presenting: viewModel.routineToDelete
        ) { routine in
            Button("Delete", role: .destructive) { viewModel.confirmDelete(routine) }
            Button("Cancel", role: .cancel) { viewModel.cancelDelete() }
        } message: { _ in
            Text("Workouts you finished with it stay in your log.")
        }
    }
    
    private func card(for routine: Routine) -> some View {
        WorkoutCard(
            item: .routine(routine),
            calories: viewModel.calories(for: routine),
            isFavorite: nil,
            onOpen: { viewModel.openWorkout(.routine(routine)) },
            onToggleFavorite: nil
        )
        .overlay(alignment: .topTrailing) {
            Button { viewModel.askToDelete(routine) } label: {
                Image(systemName: "trash.fill")
                    .font(.subheadline)
                    .foregroundStyle(.white)
                    .frame(width: 32, height: 32)
                    .background(Color.appBackground.opacity(0.7), in: .circle)
                    .frame(width: Layout.tapSize, height: Layout.tapSize)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Delete \(routine.name)")
            .accessibilityIdentifier("routine.delete.\(routine.name)")
        }
    }
    
    init(viewModel: RoutinesViewModel<ScreenId>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
}

#Preview {
    let _ = InjectableContainer.preparePreview()
    return NavigationStack {
        RoutinesScreen<AppCoordinator.ScreenId>(
            viewModel: RoutinesViewModel(screenId: .routines)
        )
    }
}
