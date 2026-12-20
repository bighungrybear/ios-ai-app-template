//
//  LogScreen.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

struct LogScreen<ScreenId: ScreenIdentifiable>: ScreenView {
    typealias ViewModelType = LogViewModel<ScreenId>
    
    @State private var viewModel: LogViewModel<ScreenId>
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                TabHeader(
                    title: "Log",
                    subtitle: nil,
                    onSearch: viewModel.openSearch,
                    onProfile: viewModel.openProfile
                )
                monthRow
                    .padding(.horizontal, Layout.sideMargin)
                MonthGridView(
                    weekdayTitles: viewModel.weekdayTitles,
                    weeks: viewModel.weeks,
                    onTapDay: viewModel.toggleDay
                )
                .padding(.horizontal, Layout.sideMargin)
                Text(viewModel.sectionTitle)
                    .sectionTitle()
                    .padding(.horizontal, Layout.sideMargin)
                entries
            }
            .padding(.bottom, 24)
        }
        .screenBackground()
        .onAppear(perform: viewModel.onAppear)
    }
    
    private var monthRow: some View {
        VStack(spacing: 0) {
            line
            HStack(spacing: 0) {
                monthButton(
                    "Previous month", systemImage: "chevron.left", id: "log.previous",
                    isEnabled: true, action: viewModel.previousMonth
                )
                Text(viewModel.monthTitle)
                    .font(.headline)
                    .foregroundStyle(Color.appLime)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
                monthButton(
                    "Next month", systemImage: "chevron.right", id: "log.next",
                    isEnabled: viewModel.canGoNext, action: viewModel.nextMonth
                )
            }
            line
        }
    }
    
    private var line: some View {
        Rectangle()
            .fill(.white.opacity(0.4))
            .frame(height: 1)
    }
    
    private func monthButton(
        _ label: String, systemImage: String, id: String, isEnabled: Bool, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Color.appPurple)
                .frame(minWidth: Layout.tapSize, minHeight: Layout.tapSize)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.35)
        .accessibilityLabel(label)
        .accessibilityIdentifier(id)
    }
    
    @ViewBuilder
    private var entries: some View {
        let rows = viewModel.entries
        if rows.isEmpty {
            EmptyMessage(viewModel.emptyText, systemImage: "calendar")
        } else {
            VStack(spacing: Layout.cardSpacing) {
                ForEach(rows) { row in
                    PillRow {
                        Image(systemName: "figure.martial.arts")
                            .font(.title3)
                            .foregroundStyle(.white)
                            .frame(width: 46, height: 46)
                            .background(Color.appPurple, in: .circle)
                    } content: {
                        Text(row.name)
                            .font(.subheadline.weight(.semibold))
                        Text(row.date)
                            .font(.footnote)
                            .foregroundStyle(Color.appPurple)
                    } trailing: {
                        StatLabel(row.minutes, systemImage: "clock.fill")
                        StatLabel(row.calories, systemImage: "flame.fill")
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(row.label)
                    .accessibilityIdentifier("log.entry")
                }
            }
            .padding(.horizontal, Layout.sideMargin)
        }
    }
    
    init(viewModel: LogViewModel<ScreenId>) {
        self._viewModel = State(wrappedValue: viewModel)
    }
}

#Preview {
    let _ = InjectableContainer.preparePreview()
    return NavigationStack {
        LogScreen<AppCoordinator.ScreenId>(
            viewModel: LogViewModel(screenId: .log)
        )
    }
}
