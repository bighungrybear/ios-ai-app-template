//
//  RecipeDetailScreen.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// Shows a recipe's details, with a button to start or resume cooking.

import SwiftUI

struct RecipeDetailScreen<ScreenId: ScreenIdentifiable>: ScreenView {
    typealias ViewModelType = RecipeDetailViewModel<ScreenId>
    
    @State private var viewModel: RecipeDetailViewModel<ScreenId>
    
    var body: some View {
        let recipe = viewModel.recipe
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(recipe.summary)
                    .font(.title3)
                    .foregroundStyle(.secondary)
                
                VStack(alignment: .leading, spacing: 6) {
                    Text("Servings: \(recipe.servings)")
                    Text("Prep: \(recipe.prepMinutes) min")
                    Text("Cook: \(recipe.cookMinutes) min")
                    Text("Total: \(recipe.totalMinutes) min")
                    Text("Difficulty: \(recipe.difficulty.title)")
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Ingredients").font(.headline)
                    ForEach(recipe.ingredients) { ingredient in
                        HStack(alignment: .firstTextBaseline) {
                            Text(ingredient.name)
                            Spacer()
                            Text(ingredient.quantity).foregroundStyle(.secondary)
                        }
                    }
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Steps").font(.headline)
                    ForEach(Array(recipe.steps.enumerated()), id: \.element.id) { index, step in
                        HStack(alignment: .firstTextBaseline) {
                            Text("\(index + 1).").fontWeight(.semibold)
                            Text(step.instruction)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .safeAreaInset(edge: .bottom) {
            Button {
                viewModel.startCookingTapped()
            } label: {
                Text(viewModel.buttonTitle)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .accessibilityIdentifier("cooking-button")
            .padding()
            .background(.bar)
        }
        .navigationTitle(recipe.name)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    init(viewModel: RecipeDetailViewModel<ScreenId>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
}

private enum PreviewScreenId: String, ScreenIdentifiable {
    case detail
}

#Preview {
    let _ = InjectableContainer.preparePreview()
    let recipe = Recipe(
        id: "preview", name: "Scrambled Eggs", summary: "Soft and creamy.",
        servings: 2, prepMinutes: 2, cookMinutes: 5, difficulty: .easy,
        ingredients: [Ingredient(id: "i1", name: "Eggs", quantity: "4")],
        steps: [RecipeStep(id: "s1", instruction: "Whisk the eggs.", timerSeconds: nil)]
    )
    return NavigationStack {
        RecipeDetailScreen<PreviewScreenId>(
            viewModel: RecipeDetailViewModel<PreviewScreenId>(screenId: .detail, recipe: recipe)
        )
    }
}
