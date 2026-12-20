//
//  FavoritesScreen.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

struct FavoritesScreen<ScreenId: ScreenIdentifiable>: ScreenView {
    typealias ViewModelType = FavoritesViewModel<ScreenId>

    @State private var viewModel: FavoritesViewModel<ScreenId>

    var body: some View {
        VStack(spacing: 8) {
            FilterChips(ItemFilter.options, selection: $viewModel.filter)
                .padding(.horizontal, Layout.sideMargin)

            ScrollView {
                let items = viewModel.items
                LazyVStack(spacing: Layout.cardSpacing) {
                    ForEach(items) { item in
                        ListedItemCard(
                            item: item,
                            calories: viewModel.calories(for: item),
                            isFavorite: viewModel.isFavorite(item),
                            onOpen: { viewModel.open(item) },
                            onToggleFavorite: { viewModel.toggleFavorite(item) }
                        )
                    }
                }
                .padding(.horizontal, Layout.sideMargin)
                .padding(.vertical, 8)
                if items.isEmpty {
                    EmptyMessage(viewModel.emptyMessage, systemImage: "star")
                }
            }
        }
        .screenBackground()
        .pushedScreenTitle("Favorites")
    }

    init(viewModel: FavoritesViewModel<ScreenId>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
}

#Preview {
    let _ = InjectableContainer.preparePreview()
    return NavigationStack {
        FavoritesScreen<AppCoordinator.ScreenId>(
            viewModel: FavoritesViewModel(screenId: .favorites)
        )
    }
}
