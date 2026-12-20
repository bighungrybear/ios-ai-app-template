//
//  WorkoutScreen.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

struct WorkoutScreen<ScreenId: ScreenIdentifiable>: ScreenView {
    typealias ViewModelType = WorkoutViewModel<ScreenId>
    
    @State private var viewModel: WorkoutViewModel<ScreenId>
    
    @ScaledMetric(relativeTo: .body) private var thumbnailSize: CGFloat = 46
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                    .purpleBand()
                Text("3 rounds")
                    .sectionTitle()
                    .padding(.horizontal, Layout.sideMargin)
                VStack(spacing: 12) {
                    ForEach(viewModel.exercises) { exercise in
                        row(for: exercise)
                    }
                }
                .padding(.horizontal, Layout.sideMargin)
                finish
                    .padding(.horizontal, Layout.sideMargin)
            }
            .padding(.bottom, 24)
        }
        .screenBackground()
        .pushedScreenTitle(viewModel.name)
    }
    
    /// The picture, with the details on a dark panel under it so that all text is readable
    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            picture
                .aspectRatio(2, contentMode: .fit)
                .clipped()
            VStack(alignment: .leading, spacing: 6) {
                Text(viewModel.name)
                    .font(.headline)
                    .foregroundStyle(Color.appLime)
                if let summary = viewModel.summary {
                    Text(summary)
                        .font(.subheadline)
                }
                WrappingRow {
                    if let level = viewModel.levelTitle {
                        StatLabel(level, systemImage: "chart.bar.fill")
                    }
                    StatLabel(viewModel.minutesText, systemImage: "clock.fill")
                    StatLabel(viewModel.caloriesText, systemImage: "flame.fill")
                }
            }
            .foregroundStyle(.white, Color.appPurple)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(Color.appBackground)
        }
        .clipShape(.rect(cornerRadius: Layout.cardRadius))
        .accessibilityElement(children: .combine)
        .overlay(alignment: .topTrailing) {
            if let isFavorite = viewModel.isFavorite, let id = viewModel.starID {
                StarButton(isOn: isFavorite, itemName: viewModel.name, id: id, action: viewModel.toggleFavorite)
            }
        }
    }
    
    @ViewBuilder
    private var picture: some View {
        if let name = viewModel.coverImageName {
            CoverPicture(name)
        } else if let first = viewModel.firstExercise {
            ExercisePicture(url: first.pictureURL, crop: first.pictureCrop)
        }
    }
    
    private func row(for exercise: Exercise) -> some View {
        Button { viewModel.openExercise(exercise) } label: {
            PillRow {
                ExercisePicture(url: exercise.pictureURL, crop: exercise.pictureCrop)
                    .frame(width: thumbnailSize, height: thumbnailSize)
                    .clipShape(.circle)
            } content: {
                Text(exercise.name)
                    .font(.subheadline.weight(.medium))
                StatLabel(Format.minutes(exercise.minutes), systemImage: "clock.fill")
            } trailing: {
                Text(exercise.amount)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Color.appPurple)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(viewModel.rowLabel(exercise))
        .accessibilityIdentifier("exercise.\(exercise.id)")
    }
    
    /// The message has its own place above the button, so showing it moves nothing.
    private var finish: some View {
        VStack(spacing: 8) {
            Label("Saved to your log", systemImage: "checkmark.circle.fill")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Color.appLime)
                .multilineTextAlignment(.center)
                .opacity(viewModel.isSavedShown ? 1 : 0)
                .accessibilityHidden(!viewModel.isSavedShown)
                .accessibilityIdentifier("workout.saved")
                .animation(.easeInOut(duration: 0.2), value: viewModel.isSavedShown)
            Button(action: viewModel.finish) {
                Text("Finish workout")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(PrimaryButtonStyle())
            .accessibilityIdentifier("workout.finish")
        }
    }
    
    init(viewModel: WorkoutViewModel<ScreenId>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
}

#Preview {
    let _ = InjectableContainer.preparePreview()
    return NavigationStack {
        WorkoutScreen<AppCoordinator.ScreenId>(
            viewModel: WorkoutViewModel(screenId: .workout, item: .builtIn(Catalog.workouts[0]))
        )
    }
}
