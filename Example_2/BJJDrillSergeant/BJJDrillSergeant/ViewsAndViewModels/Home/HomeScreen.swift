//
//  HomeScreen.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

struct HomeScreen<ScreenId: ScreenIdentifiable>: ScreenView {
    typealias ViewModelType = HomeViewModel<ScreenId>
    
    @State private var viewModel: HomeViewModel<ScreenId>
    
    /// Cards grow with the text so that nothing is cut off
    @ScaledMetric(relativeTo: .body) private var cardWidth: CGFloat = 164
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                TabHeader(
                    title: viewModel.title,
                    subtitle: viewModel.subtitle,
                    onSearch: viewModel.openSearch,
                    onProfile: viewModel.openProfile
                )
                banner
                Text("Recommended")
                    .sectionTitle()
                    .padding(.horizontal, Layout.sideMargin)
                recommended
            }
            .padding(.bottom, 24)
        }
        .screenBackground()
    }
    
    private var banner: some View {
        Button(action: viewModel.openWorkoutsTab) {
            CoverPicture("home-banner")
                .aspectRatio(2, contentMode: .fit)
                .clipShape(.rect(cornerRadius: Layout.cardRadius))
        }
        .buttonStyle(.plain)
        .purpleBand()
        .accessibilityLabel("Browse workouts")
        .accessibilityIdentifier("home.banner")
    }
    
    private var recommended: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Layout.cardSpacing) {
                ForEach(viewModel.recommended) { workout in
                    card(for: workout)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Layout.sideMargin)
        }
    }
    
    private func card(for workout: Workout) -> some View {
        let calories = Format.calories(viewModel.calories(for: workout))
        let minutes = Format.minutes(viewModel.minutes(for: workout))
        return Button { viewModel.openWorkout(.builtIn(workout)) } label: {
            SmallCard {
                CoverPicture(workout.imageName)
            } details: {
                Text(workout.name)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Color.appLime)
                WrappingRow {
                    StatLabel(minutes, systemImage: "clock.fill")
                    StatLabel(calories, systemImage: "flame.fill")
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(workout.name), \(minutes), \(calories)")
        .accessibilityIdentifier("workout.\(workout.id)")
        .frame(width: cardWidth)
        .overlay(alignment: .topTrailing) {
            StarButton(
                isOn: viewModel.isFavorite(workout),
                itemName: workout.name,
                id: "star.workout.\(workout.id)",
                action: { viewModel.toggleFavorite(workout) }
            )
        }
    }
    
    init(viewModel: HomeViewModel<ScreenId>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
}

#Preview {
    let _ = InjectableContainer.preparePreview()
    return NavigationStack {
        HomeScreen<AppCoordinator.ScreenId>(
            viewModel: HomeViewModel(screenId: .home)
        )
    }
}
