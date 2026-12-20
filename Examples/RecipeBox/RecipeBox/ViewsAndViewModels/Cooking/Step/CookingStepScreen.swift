//
//  CookingStepScreen.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

struct CookingStepScreen<ScreenId: ScreenIdentifiable>: ScreenView {
    typealias ViewModelType = CookingStepViewModel<ScreenId>
    
    @State private var viewModel: CookingStepViewModel<ScreenId>
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(viewModel.progressText)
                    .font(.headline)
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("step-progress-label")
                
                Text(viewModel.step.instruction)
                    .font(.title2)
                    .accessibilityIdentifier("step-instruction-label")
                
                if let timer = viewModel.timer {
                    CookingTimerView(timer: timer)
                }
                
                Button(action: viewModel.showIngredients) {
                    Label("Ingredients", systemImage: "list.bullet")
                }
                .accessibilityIdentifier("show-ingredients-button")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .navigationTitle(viewModel.recipe.name)
        .navigationBarTitleDisplayMode(.inline)
        .closeButton(action: viewModel.close)
        .bottomButtons {
            Button(action: viewModel.back) {
                Text("Back")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .accessibilityIdentifier("previous-step-button")
            
            Button(action: viewModel.next) {
                Text(viewModel.isLastStep ? "Finish" : "Next")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("next-step-button")
        }
    }
    
    init(viewModel: CookingStepViewModel<ScreenId>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
}

#Preview {
    NavigationStack {
        CookingStepScreen<CookingCoordinator<AppCoordinator.ScreenId>.ScreenId>(
            viewModel: CookingStepViewModel(
                screenId: .step,
                recipe: InMemoryRecipeService.sampleCategories[0].recipes[1],
                stepIndex: 3,
                timer: CookingTimer(seconds: 300)
            )
        )
    }
}
