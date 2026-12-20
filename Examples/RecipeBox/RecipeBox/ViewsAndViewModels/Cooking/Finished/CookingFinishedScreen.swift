//
//  CookingFinishedScreen.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

struct CookingFinishedScreen<ScreenId: ScreenIdentifiable>: ScreenView {
    typealias ViewModelType = CookingFinishedViewModel<ScreenId>
    
    @State private var viewModel: CookingFinishedViewModel<ScreenId>
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(.green)
                    .accessibilityHidden(true)
                
                Text("All done!")
                    .font(.largeTitle.bold())
                    .accessibilityIdentifier("finished-title")
                
                Text("Your \(viewModel.recipe.name) is ready. Enjoy!")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .padding(.top, 24)
        }
        .navigationTitle(viewModel.recipe.name)
        .navigationBarTitleDisplayMode(.inline)
        .closeButton(action: viewModel.close)
        .bottomButtons {
            Button(action: viewModel.done) {
                Text("Done")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("done-cooking-button")
        }
    }
    
    init(viewModel: CookingFinishedViewModel<ScreenId>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
}

#Preview {
    NavigationStack {
        CookingFinishedScreen<CookingCoordinator<AppCoordinator.ScreenId>.ScreenId>(
            viewModel: CookingFinishedViewModel(
                screenId: .finished,
                recipe: InMemoryRecipeService.sampleCategories[0].recipes[1]
            )
        )
    }
}
