//
//  CookingViewHelpers.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// Pieces the cooking screens share.

import SwiftUI

extension View {
    
    /// A Close button at the trailing edge, where it leaves room for Back on every screen.
    func closeButton(identifier: String = "close-cooking-button", action: @escaping () -> Void) -> some View {
        toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Close", action: action)
                    .accessibilityIdentifier(identifier)
            }
        }
    }
    
    /// The screen's main buttons, below the content, which scrolls behind them.
    func bottomButtons(@ViewBuilder _ buttons: () -> some View) -> some View {
        safeAreaInset(edge: .bottom) {
            HStack(spacing: 12, content: buttons)
                .controlSize(.large)
                .padding(.horizontal)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background(.bar)
        }
    }
}
