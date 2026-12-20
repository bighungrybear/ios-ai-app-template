//
//  ExerciseScreen.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

struct ExerciseScreen<ScreenId: ScreenIdentifiable>: ScreenView {
    typealias ViewModelType = ExerciseViewModel<ScreenId>
    
    @State private var viewModel: ExerciseViewModel<ScreenId>
    
    @ScaledMetric(relativeTo: .largeTitle) private var playSize: CGFloat = 88
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                pictureButton
                    .purpleBand()
                details
                    .padding(.horizontal, Layout.sideMargin)
                Text("Video by \(viewModel.exercise.channel)")
                    .font(.footnote)
                    .foregroundStyle(.white)
                    .padding(.horizontal, Layout.sideMargin)
            }
            .padding(.bottom, 24)
        }
        .screenBackground()
        .pushedScreenTitle(viewModel.exercise.name)
    }
    
    /// A tall video gets a tall card, a wide one a 16:9 card. The star is on the button, not in it.
    private var pictureButton: some View {
        let ratio: CGFloat = viewModel.exercise.shape == .tall ? 0.7 : 16.0 / 9.0
        return Button(action: viewModel.openVideo) {
            ExercisePicture(url: viewModel.exercise.pictureURL, crop: viewModel.exercise.pictureCrop)
                .aspectRatio(ratio, contentMode: .fit)
                .overlay {
                    Image(systemName: "play.fill")
                        .font(.system(size: playSize * 0.4))
                        .foregroundStyle(.white)
                        .frame(width: playSize, height: playSize)
                        .background(Color.appPurple, in: .circle)
                }
                .clipShape(.rect(cornerRadius: Layout.cardRadius))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Play \(viewModel.exercise.name), opens the video in YouTube")
        .accessibilityIdentifier("exercise.video")
        .overlay(alignment: .topTrailing) {
            StarButton(
                isOn: viewModel.isFavorite,
                itemName: viewModel.exercise.name,
                id: "star.exercise.\(viewModel.exercise.id)",
                action: viewModel.toggleFavorite
            )
        }
    }
    
    private var details: some View {
        VStack(spacing: 12) {
            Button(action: viewModel.openVideo) {
                Text(viewModel.exercise.name)
                    .font(.title3.bold())
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: Layout.tapSize)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(viewModel.exercise.name), opens the video in YouTube")
            .accessibilityAddTraits(.isHeader)
            .accessibilityIdentifier("exercise.name")
            Text(viewModel.exercise.summary)
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            WrappingRow {
                StatLabel(viewModel.exercise.amount, systemImage: "figure.martial.arts")
                StatLabel("3 rounds", systemImage: "repeat")
                StatLabel(viewModel.minutesText, systemImage: "clock.fill")
                StatLabel(viewModel.caloriesText, systemImage: "flame.fill")
            }
            .foregroundStyle(Color.appBackground, Color.appPurple)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(.white, in: .rect(cornerRadius: 24))
            .accessibilityElement(children: .combine)
        }
        .foregroundStyle(Color.appBackground)
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(Color.appLime, in: .rect(cornerRadius: Layout.cardRadius))
    }
    
    init(viewModel: ExerciseViewModel<ScreenId>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
}

#Preview {
    let _ = InjectableContainer.preparePreview()
    return NavigationStack {
        ExerciseScreen<AppCoordinator.ScreenId>(
            viewModel: ExerciseViewModel(screenId: .exercise, exercise: Catalog.exercises[0])
        )
    }
}
