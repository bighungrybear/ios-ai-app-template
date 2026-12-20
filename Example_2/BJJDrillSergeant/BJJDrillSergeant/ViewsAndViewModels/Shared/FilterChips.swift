//
//  FilterChips.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

/// A row of choices of which one is always selected. With large text it takes more than one row.
struct FilterChips<Value: Hashable>: View {
    private let options: [(Value, String)]
    @Binding private var selection: Value
    
    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) { chips }
            WrappingRow(spacing: 8, lineSpacing: 0) { chips }
        }
    }
    
    private var chips: some View {
        ForEach(options, id: \.0) { value, title in
            chip(title, isSelected: value == selection) { selection = value }
        }
    }
    
    private func chip(_ title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .fixedSize()
                .foregroundStyle(isSelected ? Color.appBackground : Color.appPurple)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity, minHeight: 34)
                .background(isSelected ? Color.appLime : .white, in: .capsule)
                .frame(minHeight: Layout.tapSize)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("filter.\(title.lowercased())")
    }
    
    init(_ options: [(Value, String)], selection: Binding<Value>) {
        self.options = options
        self._selection = selection
    }
}

#Preview {
    @Previewable @State var level = 1
    FilterChips([(1, "Beginner"), (2, "Intermediate"), (3, "Advanced")], selection: $level)
        .padding(.horizontal, Layout.sideMargin)
        .screenBackground()
}
