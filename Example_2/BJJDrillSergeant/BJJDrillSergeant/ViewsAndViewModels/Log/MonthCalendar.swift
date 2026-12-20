//
//  MonthCalendar.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation

/// One month of a calendar: its weeks and the dates that belong to it.
///
/// It uses calendar arithmetic only, so time zones, daylight saving changes and leap years
/// are handled by the calendar it is given.
nonisolated struct MonthCalendar: Equatable {
    static let daysPerWeek = 7
    
    let calendar: Calendar
    /// The first moment of the month
    let start: Date
    /// A moment in the middle of the month. Use it to find the month again if the time zone changes.
    let anchor: Date
    let dayCount: Int
    /// Blank cells before the first day, so weeks start on `calendar.firstWeekday`
    let leadingBlanks: Int
    
    init(containing date: Date, calendar: Calendar) {
        let interval = calendar.dateInterval(of: .month, for: date)
        let start = interval?.start ?? calendar.startOfDay(for: date)
        self.calendar = calendar
        self.start = start
        self.anchor = interval.map { $0.start.addingTimeInterval($0.duration / 2) } ?? start
        self.dayCount = max(calendar.range(of: .day, in: .month, for: start)?.count ?? 30, 1)
        let shift = calendar.component(.weekday, from: start) - calendar.firstWeekday
        self.leadingBlanks = (shift % Self.daysPerWeek + Self.daysPerWeek) % Self.daysPerWeek
    }
    
    /// Day numbers in rows of seven, with nil for blanks before the first day and after the last
    var weeks: [[Int?]] {
        var cells = [Int?](repeating: nil, count: leadingBlanks) + (1...dayCount).map { Optional($0) }
        while cells.count % Self.daysPerWeek != 0 {
            cells.append(nil)
        }
        return stride(from: 0, to: cells.count, by: Self.daysPerWeek).map {
            Array(cells[$0..<$0 + Self.daysPerWeek])
        }
    }
    
    /// Short weekday names, starting with the calendar's first weekday
    var weekdayTitles: [String] {
        let symbols = calendar.shortStandaloneWeekdaySymbols
        guard symbols.count == Self.daysPerWeek else {
            return (1...Self.daysPerWeek).map(String.init)
        }
        let first = calendar.firstWeekday - 1
        return (0..<Self.daysPerWeek).map { symbols[(first + $0) % Self.daysPerWeek] }
    }
    
    func contains(_ date: Date) -> Bool {
        calendar.isDate(date, equalTo: start, toGranularity: .month)
    }
    
    /// The day number of a date in this month, or nil if it is in another month
    func day(of date: Date) -> Int? {
        contains(date) ? calendar.component(.day, from: date) : nil
    }
    
    /// A moment on the given day of this month
    func date(ofDay day: Int) -> Date? {
        calendar.date(byAdding: .day, value: day - 1, to: start)
    }
    
    /// The month this many months later (earlier if negative)
    func adding(months: Int) -> MonthCalendar? {
        guard let date = calendar.date(byAdding: .month, value: months, to: anchor) else { return nil }
        return MonthCalendar(containing: date, calendar: calendar)
    }
    
    func isBefore(_ other: MonthCalendar) -> Bool {
        start < other.start
    }
}
