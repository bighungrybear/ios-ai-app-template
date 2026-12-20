//
//  EmptyMessage.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

/// Says that there is nothing to show.
struct EmptyMessage: View {
    private let text: String
    private let systemImage: String
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.largeTitle)
                .foregroundStyle(Color.appLightPurple)
                .accessibilityHidden(true)
            Text(text)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, Layout.sideMargin)
        .padding(.vertical, 24)
        .frame(maxWidth: .infinity)
    }
    
    init(_ text: String, systemImage: String) {
        self.text = text
        self.systemImage = systemImage
    }
}

#Preview {
    EmptyMessage("No workouts finished this month.", systemImage: "calendar")
        .screenBackground()
}
