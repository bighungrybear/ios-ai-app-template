//
//  TabsView.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

/// The app's root view: the four tabs with the tab bar below them.
struct TabsView: View {
    @Bindable var coordinator: TabCoordinator
    
    var body: some View {
        VStack(spacing: 0) {
            // The system's tab view keeps every tab's stack and scroll position, and hides the
            // other tabs from VoiceOver. Only its bar is replaced.
            TabView(selection: $coordinator.selected) {
                ForEach(AppTab.allCases, id: \.self) { tab in
                    CoordinatorView(coordinator: coordinator.coordinator(for: tab))
                        .toolbar(.hidden, for: .tabBar)
                        .tag(tab)
                }
            }
            TabBar(selected: $coordinator.selected)
                // Like the system's bars, it stops growing at the largest non-accessibility size
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        }
        .ignoresSafeArea(.keyboard)
        .background(Color.appBackground)
    }
}

/// The kit's flat light purple bar. The system tab bar draws its own background from iOS 26 on.
private struct TabBar: View {
    @Binding var selected: AppTab
    
    /// The same for all symbols, so that the labels line up
    @ScaledMetric(relativeTo: .title3) private var iconHeight: CGFloat = 26
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                button(for: tab)
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 6)
        .background(Color.appLightPurple)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isTabBar)
    }
    
    private func button(for tab: AppTab) -> some View {
        Button {
            selected = tab
        } label: {
            VStack(spacing: 2) {
                Image(systemName: tab.systemImage)
                    .font(.title3)
                    .frame(height: iconHeight)
                Text(tab.title)
                    .font(.caption2.weight(.semibold))
                    .lineLimit(1)
            }
            // White on light purple is required by R14.4 despite its low contrast. Never make it dark.
            .foregroundStyle(.white)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, minHeight: Layout.tapSize)
            .background {
                if tab == selected {
                    RoundedRectangle(cornerRadius: 16).fill(Color.appPurple)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(tab == selected ? .isSelected : [])
        .accessibilityIdentifier("tab.\(tab.rawValue)")
    }
}

#Preview {
    let _ = InjectableContainer.preparePreview()
    return TabsView(coordinator: TabCoordinator())
}
