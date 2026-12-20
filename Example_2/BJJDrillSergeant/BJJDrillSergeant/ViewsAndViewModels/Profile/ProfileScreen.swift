//
//  ProfileScreen.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

struct ProfileScreen<ScreenId: ScreenIdentifiable>: ScreenView {
    typealias ViewModelType = ProfileViewModel<ScreenId>

    @State private var viewModel: ProfileViewModel<ScreenId>
    @ScaledMetric(relativeTo: .largeTitle) private var circleSize = 96.0

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                header
                statsCard
                VStack(spacing: 8) {
                    row("Edit profile", systemImage: "person.fill", id: "profile.edit", action: viewModel.openEditProfile)
                    row("Favorites", systemImage: "star.fill", id: "profile.favorites", action: viewModel.openFavorites)
                }
                .padding(.horizontal, Layout.sideMargin)
                .padding(.vertical, 32)
            }
        }
        .screenBackground()
        .pushedScreenTitle("Profile")
    }

    private var header: some View {
        VStack(spacing: 10) {
            Circle()
                .fill(Color.appPurple)
                .frame(width: circleSize, height: circleSize)
                .overlay {
                    if let initial = viewModel.initial {
                        Text(initial)
                            .font(.largeTitle.bold())
                            .minimumScaleFactor(0.5)
                            .lineLimit(1)
                    } else {
                        Image(systemName: "person.fill")
                            .font(.largeTitle)
                    }
                }
                .accessibilityHidden(true)
            Text(viewModel.title)
                .font(.title2.bold())
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
        }
        .purpleBand()
    }

    /// Overlaps the band: its top half has the band's color behind it
    private var statsCard: some View {
        HStack(spacing: 0) {
            stat(viewModel.weight, "Weight", spoken: viewModel.hasWeight ? viewModel.weight : "Not set")
            divider
            stat("\(viewModel.workoutsFinished)", "Workouts", spoken: "\(viewModel.workoutsFinished) finished")
            divider
            stat(viewModel.minutesTrained, "Trained", spoken: "\(viewModel.minutesTrained) trained")
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 14)
        .foregroundStyle(.white)
        .background(Color.appPurple, in: .rect(cornerRadius: Layout.cardRadius))
        .padding(.horizontal, Layout.sideMargin)
        .background {
            VStack(spacing: 0) {
                Color.appLightPurple
                Color.clear
            }
        }
    }

    private func stat(_ value: String, _ caption: String, spoken: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.headline)
            Text(caption)
                .font(.caption)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(caption)
        .accessibilityValue(spoken)
    }

    private var divider: some View {
        Rectangle()
            .fill(.white.opacity(0.7))
            .frame(width: 1)
    }

    private func row(_ title: String, systemImage: String, id: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 20) {
                Circle()
                    .fill(Color.appPurple)
                    .frame(width: 48, height: 48)
                    .overlay {
                        Image(systemName: systemImage)
                            .foregroundStyle(.white)
                    }
                    .accessibilityHidden(true)
                Text(title)
                    .font(.title3)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .foregroundStyle(Color.appLime)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: Layout.tapSize)
            .padding(.vertical, 6)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(id)
    }

    init(viewModel: ProfileViewModel<ScreenId>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
}

#Preview {
    let _ = InjectableContainer.preparePreview()
    return NavigationStack {
        ProfileScreen<AppCoordinator.ScreenId>(
            viewModel: ProfileViewModel(screenId: .profile)
        )
    }
}
