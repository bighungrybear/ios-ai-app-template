//
//  ScreenStyle.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// Styles that screens share: background, purple band, section title and navigation bar.

import SwiftUI

extension View {
    
    /// The app's dark background behind the whole screen.
    func screenBackground() -> some View {
        frame(maxWidth: .infinity, maxHeight: .infinity)
            .background { Color.appBackground.ignoresSafeArea() }
    }
    
    /// A full-width light purple band behind a picture. It adds the side margins itself.
    func purpleBand() -> some View {
        padding(.horizontal, Layout.sideMargin)
            .padding(.vertical, 22)
            .frame(maxWidth: .infinity)
            // White on light purple is required by R14.4 despite its low contrast. Never make it dark.
            .foregroundStyle(.white, .white)
            .background(Color.appLightPurple)
    }
    
    /// A lime title above a section.
    func sectionTitle() -> some View {
        font(.title3.weight(.medium))
            .foregroundStyle(Color.appLime)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
    
    /// The navigation bar of a screen that is not the first of its tab.
    func pushedScreenTitle(_ title: String) -> some View {
        navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(title)
                        .font(.title3.bold())
                        .foregroundStyle(Color.appPurple)
                        .lineLimit(2)
                        .minimumScaleFactor(0.5)
                        .multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader)
                }
            }
            .toolbarBackground(Color.appBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .tint(.appLime)
    }
}

#Preview {
    NavigationStack {
        VStack(alignment: .leading, spacing: 24) {
            CoverPicture("mat-basics")
                .frame(height: 150)
                .clipShape(.rect(cornerRadius: Layout.cardRadius))
                .purpleBand()
            Text("Exercises")
                .sectionTitle()
                .padding(.horizontal, Layout.sideMargin)
            Spacer()
        }
        .screenBackground()
        .pushedScreenTitle("Mat Basics")
    }
}
