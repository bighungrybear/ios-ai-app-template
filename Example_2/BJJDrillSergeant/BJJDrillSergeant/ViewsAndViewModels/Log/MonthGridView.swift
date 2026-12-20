//
//  MonthGridView.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

/// The weekday names and the white card with the days of a month.
///
/// A day with workouts has a bold purple number and a dot, today a lime circle,
/// and the selected day a purple circle with a white number. Together, the selected day
/// keeps its purple circle and gets a lime ring.
struct MonthGridView: View {
    let weekdayTitles: [String]
    let weeks: [[LogDay?]]
    let onTapDay: (Int) -> Void
    
    private let columnInset: CGFloat = 7
    
    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 0) {
                ForEach(weekdayTitles.indices, id: \.self) { index in
                    Text(weekdayTitles[index])
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .padding(.vertical, 2)
                        .padding(.horizontal, 6)
                        .frame(maxWidth: .infinity)
                        .background(Color.appPurple, in: .capsule)
                        .padding(.horizontal, 1)
                }
            }
            .padding(.horizontal, columnInset)
            .accessibilityHidden(true)
            
            Grid(horizontalSpacing: 0, verticalSpacing: 2) {
                ForEach(weeks.indices, id: \.self) { row in
                    GridRow {
                        ForEach(0..<MonthCalendar.daysPerWeek, id: \.self) { column in
                            if let day = weeks[row][column] {
                                DayButton(day: day) { onTapDay(day.number) }
                            } else {
                                Color.clear
                                    .frame(minHeight: Layout.tapSize)
                                    .accessibilityHidden(true)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, columnInset - 1)
            .padding(.vertical, 8)
            .background(.white, in: .rect(cornerRadius: Layout.cardRadius))
            .overlay {
                RoundedRectangle(cornerRadius: Layout.cardRadius)
                    .strokeBorder(Color.appLime, lineWidth: 1)
            }
        }
    }
}

private struct DayButton: View {
    let day: LogDay
    let action: () -> Void
    
    @ScaledMetric(relativeTo: .footnote) private var circleSize: CGFloat = 32
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 1) {
                Text("\(day.number)")
                    .font(.footnote.weight(day.workoutCount > 0 ? .bold : .regular))
                    .foregroundStyle(numberColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(width: min(circleSize, 40), height: min(circleSize, 40))
                    .background { circle }
                Circle()
                    .fill(day.workoutCount > 0 ? Color.appPurple : .clear)
                    .frame(width: 5, height: 5)
            }
            .frame(maxWidth: .infinity, minHeight: Layout.tapSize)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(day.label)
        .accessibilityAddTraits(day.isSelected ? .isSelected : [])
        .accessibilityIdentifier("log.day.\(day.number)")
    }
    
    private var numberColor: Color {
        if day.isSelected {
            .white
        } else if day.workoutCount > 0 && !day.isToday {
            .appPurple
        } else {
            .appBackground
        }
    }
    
    @ViewBuilder
    private var circle: some View {
        if day.isSelected {
            Circle().fill(Color.appPurple)
                .overlay { if day.isToday { Circle().strokeBorder(Color.appLime, lineWidth: 3) } }
        } else if day.isToday {
            Circle().fill(Color.appLime)
        }
    }
}

#Preview {
    let _ = InjectableContainer.preparePreview()
    let month = MonthCalendar(containing: .now, calendar: .current)
    let weeks: [[LogDay?]] = month.weeks.map { week in
        week.map { number in
            number.map {
                LogDay(number: $0, isToday: $0 == 9, isSelected: $0 == 12 || $0 == 9,
                       workoutCount: $0 % 5 == 0 ? 2 : 0, label: "\($0)")
            }
        }
    }
    return MonthGridView(weekdayTitles: month.weekdayTitles, weeks: weeks, onTapDay: { _ in })
        .padding(.horizontal, Layout.sideMargin)
        .screenBackground()
}
