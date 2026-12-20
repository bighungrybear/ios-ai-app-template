//
//  PickExercisesScreen.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

struct PickExercisesScreen<ScreenId: ScreenIdentifiable>: ScreenView {
    typealias ViewModelType = PickExercisesViewModel<ScreenId>
    
    @State private var viewModel: PickExercisesViewModel<ScreenId>
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        let columns = dynamicTypeSize > .xLarge ? 1 : 2
        ScrollView {
            LazyVStack(alignment: .leading, spacing: Layout.cardSpacing) {
                ForEach(viewModel.groups, id: \.level) { group in
                    Text(group.level.title)
                        .sectionTitle()
                        .padding(.top, Layout.cardSpacing)
                    ForEach(rows(of: group.exercises, columns: columns), id: \.first?.id) { row in
                        HStack(spacing: Layout.cardSpacing) {
                            ForEach(row) { exercise in
                                card(for: exercise)
                            }
                            if row.count < columns {
                                Color.clear.frame(maxWidth: .infinity)
                            }
                        }
                        .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(.horizontal, Layout.sideMargin)
            .padding(.bottom, Layout.cardSpacing)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button("Next") { viewModel.goOn() }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(!viewModel.draft.canGoOn)
                .accessibilityIdentifier("flow.next")
                .padding(.horizontal, Layout.sideMargin)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .background(Color.appBackground)
        }
        .screenBackground()
        .pushedScreenTitle("Create your routine")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Cancel") { viewModel.cancel() }
                    .accessibilityIdentifier("flow.cancel")
            }
        }
    }
    
    private func rows(of exercises: [Exercise], columns: Int) -> [[Exercise]] {
        stride(from: 0, to: exercises.count, by: columns).map {
            Array(exercises[$0..<min($0 + columns, exercises.count)])
        }
    }
    
    private func card(for exercise: Exercise) -> some View {
        let position = viewModel.position(of: exercise)
        let isPicked = position != nil
        return Button { viewModel.toggle(exercise) } label: {
            SmallCard(badge: CardBadge(systemImage: isPicked ? "checkmark" : "plus", isOn: isPicked)) {
                ExercisePicture(url: exercise.pictureURL, crop: exercise.pictureCrop)
                    .overlay(alignment: .topLeading) {
                        if let position {
                            Text("\(position)")
                                .font(.callout.bold())
                                .foregroundStyle(Color.appBackground)
                                .frame(minWidth: 28, minHeight: 28)
                                .background(Color.appLime, in: .circle)
                                .padding(8)
                        }
                    }
            } details: {
                Text(exercise.name)
                    .font(.footnote)
                    .foregroundStyle(Color.appLime)
                StatLabel(Format.minutes(exercise.minutes), systemImage: "clock.fill")
                StatLabel(exercise.amount, systemImage: "repeat")
            }
            .overlay {
                if isPicked {
                    RoundedRectangle(cornerRadius: Layout.cardRadius)
                        .strokeBorder(Color.appLime, lineWidth: 3)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(exercise.name), \(Format.minutes(exercise.minutes)), \(exercise.amount)")
        .accessibilityValue(viewModel.accessibilityValue(for: exercise))
        .accessibilityAddTraits(isPicked ? .isSelected : [])
        .accessibilityIdentifier("pick.\(exercise.id)")
    }
    
    init(viewModel: PickExercisesViewModel<ScreenId>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
}

#Preview {
    let _ = InjectableContainer.preparePreview()
    return NavigationStack {
        PickExercisesScreen<RoutineFlowCoordinator<AppCoordinator.ScreenId>.ScreenId>(
            viewModel: PickExercisesViewModel(screenId: .pickExercises, draft: RoutineDraft())
        )
    }
}
