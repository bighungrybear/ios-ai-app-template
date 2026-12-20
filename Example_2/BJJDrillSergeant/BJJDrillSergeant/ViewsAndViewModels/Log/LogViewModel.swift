//
//  LogViewModel.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI
import Combine

/// One day of the calendar
nonisolated struct LogDay: Equatable {
    let number: Int
    let isToday: Bool
    let isSelected: Bool
    let workoutCount: Int
    /// For VoiceOver, such as "March 15, today, 2 workouts"
    let label: String
}

/// One finished workout in the list
nonisolated struct LogRow: Identifiable, Equatable {
    let id: UUID
    let name: String
    let minutes: String
    let calories: String
    let date: String
    let label: String
}

/// The Log tab: a calendar and the finished workouts.
@Observable
final class LogViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    
    /// What this screen asks its coordinator to do
    enum Event {
        case openSearch
        case openProfile
    }
    
    // MARK: - Properties
    
    let screenId: ScreenId
    
    var eventSubject = PassthroughSubject<Event, Never>()
    var cancellables = Set<AnyCancellable>()
    
    @ObservationIgnored
    @InjectableProperty private var store: AppDataStore
    
    @ObservationIgnored
    @InjectableProperty private var clock: AppClock
    
    @ObservationIgnored
    @InjectableProperty private var appModel: AppModel
    
    /// A moment in the month the user looks at. Nil until the screen first appears: the current month.
    private var anchor: Date?
    /// "Now" as of the last refresh. Nil until the screen first appears.
    private var refreshedAt: Date?
    private(set) var selectedDay: Int?
    
    @ObservationIgnored
    private var isListening = false
    
    // MARK: - Init
    
    init(screenId: ScreenId) {
        self.screenId = screenId
    }
    
    // MARK: - Calendar
    
    private var calendar: Calendar { clock.calendar() }
    private var now: Date { refreshedAt ?? clock.now() }
    private var currentMonth: MonthCalendar { MonthCalendar(containing: now, calendar: calendar) }
    
    /// The month shown. It is never after the current month.
    private var month: MonthCalendar {
        let shown = MonthCalendar(containing: anchor ?? now, calendar: calendar)
        return currentMonth.isBefore(shown) ? currentMonth : shown
    }
    
    private var locale: Locale { calendar.locale ?? .current }
    
    private func style() -> Date.FormatStyle {
        Date.FormatStyle(locale: locale, calendar: calendar, timeZone: calendar.timeZone)
    }
    
    var monthTitle: String {
        month.start.formatted(style().year().month(.wide))
    }
    
    var weekdayTitles: [String] {
        month.weekdayTitles.map { $0.uppercased(with: locale) }
    }
    
    var canGoNext: Bool {
        month.isBefore(currentMonth)
    }
    
    /// Day numbers in rows of seven, with nil for blanks
    var weeks: [[LogDay?]] {
        let month = month
        let isCurrent = !month.isBefore(currentMonth)
        let today = isCurrent ? month.day(of: now) : nil
        let counts = Dictionary(grouping: monthEntries.compactMap { month.day(of: $0.finishedAt) }, by: { $0 })
            .mapValues(\.count)
        return month.weeks.map { week in
            week.map { number in
                number.map { day(number: $0, in: month, today: today, workouts: counts[$0] ?? 0) }
            }
        }
    }
    
    private func day(number: Int, in month: MonthCalendar, today: Int?, workouts: Int) -> LogDay {
        let isToday = number == today
        var label = dayName(number, in: month)
        if isToday {
            label += ", today"
        }
        if workouts > 0 {
            label += workouts == 1 ? ", 1 workout" : ", \(workouts) workouts"
        }
        return LogDay(
            number: number,
            isToday: isToday,
            isSelected: number == selectedDay,
            workoutCount: workouts,
            label: label
        )
    }
    
    private func dayName(_ number: Int, in month: MonthCalendar) -> String {
        guard let date = month.date(ofDay: number) else { return "\(number)" }
        return date.formatted(style().month(.wide).day())
    }
    
    // MARK: - Entries
    
    /// The month's entries, newest first
    private var monthEntries: [LogEntry] {
        let month = month
        return store.log.enumerated()
            .filter { month.contains($0.element.finishedAt) }
            .sorted { first, second in
                first.element.finishedAt == second.element.finishedAt
                    ? first.offset < second.offset
                    : first.element.finishedAt > second.element.finishedAt
            }
            .map(\.element)
    }
    
    var entries: [LogRow] {
        let month = month
        let shown = monthEntries.filter { selectedDay == nil || month.day(of: $0.finishedAt) == selectedDay }
        let dateStyle = Date.FormatStyle(
            date: .abbreviated, time: .shortened,
            locale: locale, calendar: calendar, timeZone: calendar.timeZone
        )
        return shown.map { entry in
            let minutes = Format.minutes(entry.minutes)
            let calories = Format.calories(entry.calories)
            let date = entry.finishedAt.formatted(dateStyle)
            return LogRow(
                id: entry.id,
                name: entry.name,
                minutes: minutes,
                calories: calories,
                date: date,
                label: "\(entry.name), \(minutes), \(calories), \(date)"
            )
        }
    }
    
    /// Says what the list shows: the month or the selected day
    var sectionTitle: String {
        if let selectedDay {
            return "Workouts on \(dayName(selectedDay, in: month))"
        }
        return "Workouts in \(monthTitle)"
    }
    
    var emptyText: String {
        if let selectedDay {
            return "No workouts finished on \(dayName(selectedDay, in: month))."
        }
        return "No workouts finished in \(monthTitle)."
    }
    
    // MARK: - Public API
    
    /// Call when the screen appears. It starts listening for the app becoming active.
    func onAppear() {
        if !isListening {
            isListening = true
            appModel.lifecyclePublisher
                .filter { $0 == .didBecomeActive }
                .sink { [weak self] _ in self?.refresh() }
                .store(in: &cancellables)
        }
        refresh()
    }
    
    /// Updates today and the limit. The month the user looks at stays.
    func refresh() {
        anchor = anchor ?? clock.now()
        refreshedAt = clock.now()
        let shown = month
        anchor = shown.anchor
        if let selectedDay, selectedDay > shown.dayCount {
            self.selectedDay = nil
        }
    }
    
    func previousMonth() {
        move(by: -1)
    }
    
    func nextMonth() {
        guard canGoNext else { return }
        move(by: 1)
    }
    
    /// Selects a day, or selects nothing if it already is selected.
    func toggleDay(_ number: Int) {
        guard (1...month.dayCount).contains(number) else { return }
        selectedDay = selectedDay == number ? nil : number
    }
    
    func openSearch() {
        eventSubject.send(.openSearch)
    }
    
    func openProfile() {
        eventSubject.send(.openProfile)
    }
    
    private func move(by months: Int) {
        guard let target = month.adding(months: months) else { return }
        anchor = target.anchor
        selectedDay = nil
    }
}
