//
//  SearchScreen.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

struct SearchScreen<ScreenId: ScreenIdentifiable>: ScreenView {
    typealias ViewModelType = SearchViewModel<ScreenId>

    @State private var viewModel: SearchViewModel<ScreenId>
    @FocusState private var isFieldFocused: Bool
    /// Kept here, not in the view model, so that coming back to the screen does not focus the field again
    @State private var didFocusField = false

    var body: some View {
        VStack(spacing: 8) {
            VStack(spacing: 8) {
                searchField
                FilterChips(ItemFilter.options, selection: $viewModel.filter)
            }
            .padding(.horizontal, Layout.sideMargin)

            ScrollView {
                let results = viewModel.results
                LazyVStack(spacing: Layout.cardSpacing) {
                    ForEach(results) { item in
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
                if results.isEmpty {
                    EmptyMessage("Nothing found. Try other words.", systemImage: "magnifyingglass")
                }
            }
            .scrollDismissesKeyboard(.immediately)
        }
        .screenBackground()
        .pushedScreenTitle("Search")
        .onAppear {
            if !didFocusField {
                didFocusField = true
                isFieldFocused = true
            }
        }
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            TextField(
                "Search", text: $viewModel.query,
                prompt: Text("Search").foregroundStyle(Color.gray)
            )
            .focused($isFieldFocused)
            .submitLabel(.search)
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .accessibilityLabel("Search")
            .accessibilityIdentifier("search.field")
            if !viewModel.query.isEmpty {
                Button {
                    viewModel.query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.gray)
                        .frame(minWidth: Layout.tapSize, minHeight: Layout.tapSize)
                        .contentShape(.rect)
                }
                .padding(.trailing, -12)
                .accessibilityLabel("Clear search")
                .accessibilityIdentifier("search.clear")
            }
        }
        .foregroundStyle(Color.appBackground)
        .tint(Color.appPurple)
        .padding(.horizontal, 16)
        .frame(minHeight: Layout.tapSize)
        .background(.white, in: .capsule)
    }

    init(viewModel: SearchViewModel<ScreenId>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
}

#Preview {
    let _ = InjectableContainer.preparePreview()
    return NavigationStack {
        SearchScreen<AppCoordinator.ScreenId>(
            viewModel: SearchViewModel(screenId: .search)
        )
    }
}
