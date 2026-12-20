//
//  NameRoutineScreen.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

struct NameRoutineScreen<ScreenId: ScreenIdentifiable>: ScreenView {
    typealias ViewModelType = NameRoutineViewModel<ScreenId>
    
    @State private var viewModel: NameRoutineViewModel<ScreenId>
    
    var body: some View {
        @Bindable var draft = viewModel.draft
        ScrollView {
            VStack(alignment: .leading, spacing: Layout.cardSpacing) {
                Text("Name")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color.appPurple)
                    .accessibilityHidden(true)
                TextField("Name", text: $draft.name)
                    .foregroundStyle(Color.appBackground)
                    .tint(Color.appPurple)
                    .submitLabel(.done)
                    .padding(.horizontal, 16)
                    .frame(minHeight: Layout.tapSize)
                    .background(.white, in: .rect(cornerRadius: 16))
                    .accessibilityIdentifier("flow.name")
                    .onChange(of: draft.name) { viewModel.limitName() }
                WrappingRow {
                    StatLabel(Format.minutes(viewModel.totalMinutes), systemImage: "clock.fill")
                    StatLabel(Format.calories(viewModel.totalCalories), systemImage: "flame.fill")
                }
                .foregroundStyle(.white, Color.appPurple)
                .padding(.vertical, 4)
                ForEach(Array(viewModel.exercises.enumerated()), id: \.offset) { index, exercise in
                    PillRow {
                        Text("\(index + 1)")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(width: 36, height: 36)
                            .background(Color.appPurple, in: .circle)
                            .accessibilityHidden(true)
                    } content: {
                        Text(exercise.name)
                            .font(.subheadline.weight(.medium))
                        StatLabel(Format.minutes(exercise.minutes), systemImage: "clock.fill")
                    } trailing: {
                        Text(exercise.amount)
                            .font(.footnote)
                            .foregroundStyle(Color.appPurple)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.horizontal, Layout.sideMargin)
            .padding(.vertical, Layout.cardSpacing)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button("Save") { viewModel.save() }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(!draft.canSave)
                .accessibilityIdentifier("flow.save")
                .padding(.horizontal, Layout.sideMargin)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .background(Color.appBackground)
        }
        .screenBackground()
        .pushedScreenTitle("Name your routine")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Cancel") { viewModel.cancel() }
                    .accessibilityIdentifier("flow.cancel")
            }
        }
    }
    
    init(viewModel: NameRoutineViewModel<ScreenId>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
}

#Preview {
    let _ = InjectableContainer.preparePreview()
    return NavigationStack {
        NameRoutineScreen<RoutineFlowCoordinator<AppCoordinator.ScreenId>.ScreenId>(
            viewModel: NameRoutineViewModel(screenId: .nameRoutine, draft: RoutineDraft())
        )
    }
}
