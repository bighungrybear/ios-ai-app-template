//
//  StarButton.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

/// Adds or removes a favorite.
///
/// Put it on a card that is a button with `.overlay(alignment: .topTrailing)` on the button, not inside
/// its label. Then the star and the card each get their own taps.
struct StarButton: View {
    private let isOn: Bool
    private let itemName: String
    private let id: String
    private let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: "star.fill")
                .foregroundStyle(isOn ? Color.appLime : .white)
                .shadow(color: .black.opacity(0.7), radius: 2)
                .frame(minWidth: Layout.tapSize, minHeight: Layout.tapSize)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Favorite \(itemName)")
        .accessibilityValue(isOn ? "Favorite" : "Not favorite")
        .accessibilityIdentifier(id)
    }
    
    init(isOn: Bool, itemName: String, id: String, action: @escaping () -> Void) {
        self.isOn = isOn
        self.itemName = itemName
        self.id = id
        self.action = action
    }
}

#Preview {
    HStack {
        StarButton(isOn: true, itemName: "Mat Basics", id: "star.workout.mat-basics") {}
        StarButton(isOn: false, itemName: "Sprawl", id: "star.exercise.11") {}
    }
    .screenBackground()
}
