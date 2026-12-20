//
//  CookingPrepareScreen.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

struct CookingPrepareScreen<ScreenId: ScreenIdentifiable>: ScreenView {
    typealias ViewModelType = CookingPrepareViewModel<ScreenId>
    
    @State private var viewModel: CookingPrepareViewModel<ScreenId>
    
    var body: some View {
        List {
            Section("Get your ingredients ready") {
                ForEach(viewModel.recipe.ingredients) { ingredient in
                    row(for: ingredient)
                }
            }
        }
        .navigationTitle(viewModel.recipe.name)
        .navigationBarTitleDisplayMode(.inline)
        .closeButton(action: viewModel.close)
        .bottomButtons {
            Button(action: viewModel.begin) {
                Text("Begin")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("begin-button")
        }
    }
    
    private func row(for ingredient: Ingredient) -> some View {
        let isChecked = viewModel.isChecked(ingredient)
        
        return Button {
            viewModel.toggle(ingredient)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: isChecked ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isChecked ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
                    .accessibilityHidden(true)
                LabeledContent(ingredient.name, value: ingredient.quantity)
            }
        }
        .foregroundStyle(.primary)
        .accessibilityAddTraits(isChecked ? .isSelected : [])
        .accessibilityIdentifier("ingredient-row-\(ingredient.id)")
    }
    
    init(viewModel: CookingPrepareViewModel<ScreenId>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
}

#Preview {
    NavigationStack {
        CookingPrepareScreen<CookingCoordinator<AppCoordinator.ScreenId>.ScreenId>(
            viewModel: CookingPrepareViewModel(
                screenId: .prepare,
                recipe: InMemoryRecipeService.sampleCategories[0].recipes[1]
            )
        )
    }
}
