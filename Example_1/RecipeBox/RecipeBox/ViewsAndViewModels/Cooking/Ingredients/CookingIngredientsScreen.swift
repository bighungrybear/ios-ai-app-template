//
//  CookingIngredientsScreen.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

struct CookingIngredientsScreen<ScreenId: ScreenIdentifiable>: ScreenView {
    typealias ViewModelType = CookingIngredientsViewModel<ScreenId>
    
    @State private var viewModel: CookingIngredientsViewModel<ScreenId>
    
    var body: some View {
        // A sheet is outside the flow's navigation stack, so it needs its own for the title and Close
        NavigationStack {
            List(viewModel.recipe.ingredients) { ingredient in
                LabeledContent(ingredient.name, value: ingredient.quantity)
            }
            .navigationTitle("Ingredients")
            .navigationBarTitleDisplayMode(.inline)
            .closeButton(identifier: "close-ingredients-button", action: viewModel.close)
        }
    }
    
    init(viewModel: CookingIngredientsViewModel<ScreenId>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
}

#Preview {
    CookingIngredientsScreen<CookingCoordinator<AppCoordinator.ScreenId>.ScreenId>(
        viewModel: CookingIngredientsViewModel(
            screenId: .ingredients,
            recipe: InMemoryRecipeService.sampleCategories[0].recipes[1]
        )
    )
}
