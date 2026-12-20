//
//  HomeScreen.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// The root screen: recipes grouped by category.

import SwiftUI

struct HomeScreen<ScreenId: ScreenIdentifiable>: ScreenView {
    typealias ViewModelType = HomeViewModel<ScreenId>
    
    @State private var viewModel: HomeViewModel<ScreenId>
    
    var body: some View {
        content
            .navigationTitle("Recipes")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    presentationMenu
                }
            }
            // Starts only the first load; returning from a pushed screen does not reload.
            .task { viewModel.loadIfNeeded() }
    }
    
    @ViewBuilder
    private var content: some View {
        if let categories = viewModel.categories {
            List {
                ForEach(categories) { category in
                    Section(category.name) {
                        ForEach(category.recipes) { recipe in
                            row(for: recipe)
                        }
                    }
                }
            }
            .accessibilityIdentifier("recipe-list")
        } else {
            ProgressView("Loading recipes")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    private func row(for recipe: Recipe) -> some View {
        Button {
            viewModel.openRecipe(recipe)
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(recipe.name)
                    .font(.headline)
                Text("\(recipe.totalMinutes) min · \(recipe.difficulty.title)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("recipe-row-\(recipe.id)")
    }
    
    private var presentationMenu: some View {
        Menu {
            Picker("Cooking opens as", selection: $viewModel.cookingPresentation) {
                ForEach(CookingPresentation.allCases, id: \.self) { choice in
                    Text(choice.title)
                        .tag(choice)
                        .accessibilityIdentifier("cooking-presentation-\(choice.rawValue)")
                }
            }
        } label: {
            Label("Cooking opens as", systemImage: "slider.horizontal.3")
        }
        .accessibilityIdentifier("cooking-presentation-menu")
    }
    
    init(viewModel: HomeViewModel<ScreenId>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
}

#Preview("Loaded") {
    let _ = InjectableContainer.preparePreview()
    return NavigationStack {
        HomeScreen<AppCoordinator.ScreenId>(
            viewModel: HomeViewModel<AppCoordinator.ScreenId>(screenId: .home)
        )
    }
}

#Preview("Loading") {
    let _ = InjectableContainer.preparePreview()
    return NavigationStack {
        HomeScreen<AppCoordinator.ScreenId>(
            viewModel: HomeViewModel<AppCoordinator.ScreenId>(
                screenId: .home,
                recipeService: InMemoryRecipeService(delay: .seconds(3600))
            )
        )
    }
}
