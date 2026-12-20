//
//  PrimaryButtonStyle.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

/// A lime capsule for a screen's main action. It is gray while disabled.
struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .multilineTextAlignment(.center)
            .foregroundStyle(isEnabled ? Color.appBackground : .white.opacity(0.6))
            .padding(.horizontal, 28)
            .padding(.vertical, 10)
            .frame(minHeight: Layout.tapSize)
            .background(isEnabled ? Color.appLime : .white.opacity(0.15), in: .capsule)
            .contentShape(.capsule)
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

#Preview {
    VStack {
        Button("Finish workout") {}
        Button("Save") {}
            .disabled(true)
    }
    .buttonStyle(PrimaryButtonStyle())
    .screenBackground()
}
