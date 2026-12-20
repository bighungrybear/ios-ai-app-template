//
//  TabHeader.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

/// The top of a tab's first screen. It adds the side margins itself.
struct TabHeader: View {
    private let title: String
    private let subtitle: String?
    private let onSearch: () -> Void
    private let onProfile: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 0) {
                Text(title)
                    .font(.title2.bold())
                    .foregroundStyle(Color.appPurple)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: Layout.tapSize, alignment: .leading)
                    .accessibilityAddTraits(.isHeader)
                iconButton("Search", systemImage: "magnifyingglass", id: "header.search", action: onSearch)
                iconButton("Profile", systemImage: "person.fill", id: "header.profile", action: onProfile)
            }
            // Lines the last icon up with the edge of the content below
            .padding(.trailing, -11)
            if let subtitle {
                Text(subtitle)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, Layout.sideMargin)
    }
    
    private func iconButton(
        _ label: String, systemImage: String, id: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Color.appPurple)
                .frame(minWidth: Layout.tapSize, minHeight: Layout.tapSize)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityIdentifier(id)
    }
    
    init(title: String, subtitle: String?, onSearch: @escaping () -> Void, onProfile: @escaping () -> Void) {
        self.title = title
        self.subtitle = subtitle
        self.onSearch = onSearch
        self.onProfile = onProfile
    }
}

#Preview {
    VStack {
        TabHeader(title: "Hi, Madison", subtitle: "Drill. Sweat. Repeat.", onSearch: {}, onProfile: {})
        Spacer()
    }
    .screenBackground()
}
