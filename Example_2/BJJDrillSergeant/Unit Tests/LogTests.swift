//
//  LogTests.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Combine
import Foundation
import Testing
@testable import BJJDrillSergeant

// MARK: - Helpers

private func calendar(
    _ identifier: Calendar.Identifier = .gregorian, zone: String = "UTC", firstWeekday: Int = 2
) throws -> Calendar {
    var calendar = Calendar(identifier: identifier)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = try #require(TimeZone(identifier: zone))
    calendar.firstWeekday = firstWeekday
    return calendar
}

private func date(
    _ year: Int, _ month: Int, _ day: Int, _ hour: Int = 12, _ minute: Int = 0, _ second: Int = 0,
    in calendar: Calendar
) throws -> Date {
    let components = DateComponents(year: year, month: month, day: day, hour: hour, minute: minute, second: second)
    return try #require(calendar.date(from: components))
}

/// A view model with a store, a fixed clock and a container of its own
@MainActor
private final class LogSetup {
    let fake: FakeClock
    let store: AppDataStore
    let appModel = AppModel()
    let container = InjectableContainer()
    let item: WorkoutItem
    lazy var viewModel = LogViewModel<AppCoordinator.ScreenId>(screenId: .log)
    
    init(now: Date, calendar: Calendar) throws {
        fake = FakeClock(now: now, calendar: calendar)
        store = makeStore(clock: fake)
        item = try builtIn("mat-basics")
        container.store(appModel)
        container.store(fake.clock)
        container.store(store)
    }
    
    /// Finishes a workout at a moment, then puts the clock back
    func finish(at moment: Date, _ workout: WorkoutItem? = nil) {
        let before = fake.now
        fake.now = moment
        store.logFinished(workout ?? item)
        fake.now = before
    }
    
    func run<R>(_ body: () throws -> R) rethrows -> R {
        try InjectableContainer.withContainer(container, perform: body)
    }
    
    /// All days of the month shown, without blanks
    func days() -> [LogDay] {
        viewModel.weeks.flatMap { $0 }.compactMap { $0 }
    }
}

// MARK: - Month grid

@MainActor
struct MonthCalendarTests {
    
    private func numbers(_ month: MonthCalendar) -> [[Int?]] {
        month.weeks
    }
    
    @Test func mondayAndSundayStarts() throws {
        // 1 March 2026 is a Sunday
        let march = try date(2026, 3, 10, in: calendar())
        let monday = MonthCalendar(containing: march, calendar: try calendar(firstWeekday: 2))
        #expect(monday.weeks.first == [nil, nil, nil, nil, nil, nil, 1])
        #expect(monday.weeks.last == [30, 31, nil, nil, nil, nil, nil])
        #expect(monday.weeks.count == 6)
        
        let sunday = MonthCalendar(containing: march, calendar: try calendar(firstWeekday: 1))
        #expect(sunday.weeks.first == [1, 2, 3, 4, 5, 6, 7])
        #expect(sunday.weeks.last == [29, 30, 31, nil, nil, nil, nil])
        #expect(sunday.weeks.count == 5)
    }
    
    @Test func weekdayTitlesFollowTheFirstWeekday() throws {
        let day = try date(2026, 3, 10, in: calendar())
        let monday = MonthCalendar(containing: day, calendar: try calendar(firstWeekday: 2))
        #expect(monday.weekdayTitles == ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"])
        let sunday = MonthCalendar(containing: day, calendar: try calendar(firstWeekday: 1))
        #expect(sunday.weekdayTitles == ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"])
        let saturday = MonthCalendar(containing: day, calendar: try calendar(firstWeekday: 7))
        #expect(saturday.weekdayTitles.first == "Sat")
    }
    
    @Test func monthsWithFourFiveAndSixRows() throws {
        let sunday = try calendar(firstWeekday: 1)
        // February 2026 starts on a Sunday and has 28 days
        #expect(MonthCalendar(containing: try date(2026, 2, 1, in: sunday), calendar: sunday).weeks.count == 4)
        // April 2026 starts on a Wednesday and has 30 days
        #expect(MonthCalendar(containing: try date(2026, 4, 1, in: sunday), calendar: sunday).weeks.count == 5)
        // August 2026 starts on a Saturday and has 31 days
        #expect(MonthCalendar(containing: try date(2026, 8, 1, in: sunday), calendar: sunday).weeks.count == 6)
        // The same February with Monday weeks needs a fifth row
        let monday = try calendar(firstWeekday: 2)
        #expect(MonthCalendar(containing: try date(2026, 2, 1, in: monday), calendar: monday).weeks.count == 5)
    }
    
    @Test func everyWeekHasSevenCellsAndEveryDayAppearsOnce() throws {
        for firstWeekday in 1...7 {
            let calendar = try calendar(firstWeekday: firstWeekday)
            for month in 1...12 {
                let grid = MonthCalendar(containing: try date(2026, month, 1, in: calendar), calendar: calendar)
                #expect(grid.weeks.allSatisfy { $0.count == 7 })
                #expect(grid.weeks.flatMap { $0 }.compactMap { $0 } == Array(1...grid.dayCount))
                #expect(grid.leadingBlanks < 7)
            }
        }
    }
    
    @Test func leapYears() throws {
        let calendar = try calendar()
        #expect(MonthCalendar(containing: try date(2028, 2, 10, in: calendar), calendar: calendar).dayCount == 29)
        #expect(MonthCalendar(containing: try date(2026, 2, 10, in: calendar), calendar: calendar).dayCount == 28)
        #expect(MonthCalendar(containing: try date(2100, 2, 10, in: calendar), calendar: calendar).dayCount == 28)
        // 1 February 2028 is a Tuesday: one blank in a Monday week
        let leap = MonthCalendar(containing: try date(2028, 2, 29, in: calendar), calendar: calendar)
        #expect(leap.leadingBlanks == 1)
        #expect(leap.day(of: try date(2028, 2, 29, 23, 59, 59, in: calendar)) == 29)
    }
    
    @Test func midnightAtTheEndOfAMonthInAnotherTimeZone() throws {
        let newYork = try calendar(zone: "America/New_York")
        let february = MonthCalendar(containing: try date(2026, 2, 10, in: newYork), calendar: newYork)
        let lastSecond = try date(2026, 2, 28, 23, 59, 59, in: newYork)  // already March in UTC
        let midnight = try date(2026, 3, 1, 0, 0, 0, in: newYork)
        #expect(february.day(of: lastSecond) == 28)
        #expect(february.day(of: midnight) == nil)
        let march = MonthCalendar(containing: midnight, calendar: newYork)
        #expect(march.day(of: midnight) == 1)
        #expect(march.day(of: lastSecond) == nil)
        #expect(march.start == midnight)
        
        let tokyo = try calendar(zone: "Asia/Tokyo")
        let april = MonthCalendar(containing: try date(2026, 4, 1, 0, 0, 0, in: tokyo), calendar: tokyo)
        #expect(april.day(of: try date(2026, 3, 31, 23, 59, 59, in: tokyo)) == nil)
        #expect(april.day(of: try date(2026, 4, 30, 23, 59, 59, in: tokyo)) == 30)
    }
    
    @Test func aMonthWithADaylightSavingChange() throws {
        let newYork = try calendar(zone: "America/New_York", firstWeekday: 1)
        // Clocks go forward on 8 March 2026 and back on 1 November 2026
        let march = MonthCalendar(containing: try date(2026, 3, 20, in: newYork), calendar: newYork)
        #expect(march.dayCount == 31)
        #expect(march.weeks.flatMap { $0 }.compactMap { $0 } == Array(1...31))
        #expect(march.day(of: try date(2026, 3, 8, 1, 59, 59, in: newYork)) == 8)
        #expect(march.day(of: try date(2026, 3, 8, 3, 0, 0, in: newYork)) == 8)
        #expect(march.day(of: try date(2026, 3, 31, 23, 59, 59, in: newYork)) == 31)
        let november = MonthCalendar(containing: try date(2026, 11, 20, in: newYork), calendar: newYork)
        #expect(november.dayCount == 30)
        let oneAM = try date(2026, 11, 1, 1, 30, in: newYork)
        #expect(november.day(of: oneAM) == 1)
        #expect(november.day(of: oneAM.addingTimeInterval(3600)) == 1)
        for day in 1...30 {
            let moment = try #require(november.date(ofDay: day))
            #expect(november.day(of: moment) == day)
        }
    }
    
    @Test func movingFromMonthToMonth() throws {
        let calendar = try calendar()
        let january = MonthCalendar(containing: try date(2027, 1, 31, in: calendar), calendar: calendar)
        let december = try #require(january.adding(months: -1))
        #expect(december.day(of: try date(2026, 12, 31, in: calendar)) == 31)
        #expect(december.isBefore(january))
        #expect(!january.isBefore(december))
        #expect(december.adding(months: 1) == january)
        // Starting at the end of a long month does not skip a short one
        let march = MonthCalendar(containing: try date(2026, 3, 31, in: calendar), calendar: calendar)
        let february = try #require(march.adding(months: -1))
        #expect(february.dayCount == 28)
    }
    
    @Test(arguments: [
        Calendar.Identifier.hebrew, .islamicUmmAlQura, .islamicCivil, .chinese, .buddhist, .japanese,
        .persian, .indian, .republicOfChina, .iso8601, .coptic, .ethiopicAmeteMihret,
    ])
    func otherCalendarsDoNotCrash(identifier: Calendar.Identifier) throws {
        for firstWeekday in [1, 2, 7] {
            var calendar = try calendar(identifier, firstWeekday: firstWeekday)
            calendar.timeZone = try #require(TimeZone(identifier: "America/New_York"))
            var month = MonthCalendar(containing: try date(2026, 3, 15, in: Calendar(identifier: .gregorian)),
                                      calendar: calendar)
            for _ in 0..<30 {
                #expect(month.weeks.allSatisfy { $0.count == 7 })
                #expect(month.weeks.flatMap { $0 }.compactMap { $0 } == Array(1...month.dayCount))
                #expect(month.weekdayTitles.count == 7)
                #expect(month.day(of: month.start) == 1)
                month = try #require(month.adding(months: -1))
            }
        }
    }
}

// MARK: - The screen's view model

@MainActor
struct LogViewModelTests {
    
    private let utc = Calendar.fixed()
    
    /// 15 March 2026, 12:00 UTC, weeks start on Monday
    private func setup(
        now: Date = Date(timeIntervalSince1970: 1_773_576_000), calendar: Calendar? = nil
    ) throws -> LogSetup {
        try LogSetup(now: now, calendar: calendar ?? utc)
    }
    
    // MARK: Months and limits
    
    @Test func opensOnTheCurrentMonth() throws {
        let setup = try setup()
        setup.run {
            #expect(setup.viewModel.monthTitle == "March 2026")
            #expect(!setup.viewModel.canGoNext)
            #expect(setup.viewModel.weekdayTitles == ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"])
            #expect(setup.viewModel.sectionTitle == "Workouts in March 2026")
        }
    }
    
    @Test func weeksStartOnTheDeviceSetting() throws {
        let setup = try setup(calendar: .fixed(firstWeekday: 1))
        setup.run {
            #expect(setup.viewModel.weekdayTitles.first == "SUN")
            #expect(setup.viewModel.weeks.first?.compactMap { $0?.number } == [1, 2, 3, 4, 5, 6, 7])
            #expect(setup.viewModel.weeks.count == 5)
        }
    }
    
    @Test func nextIsDisabledInTheCurrentMonth() throws {
        let setup = try setup()
        setup.run {
            setup.viewModel.nextMonth()
            #expect(setup.viewModel.monthTitle == "March 2026")
            setup.viewModel.previousMonth()
            #expect(setup.viewModel.monthTitle == "February 2026")
            #expect(setup.viewModel.canGoNext)
            setup.viewModel.nextMonth()
            #expect(setup.viewModel.monthTitle == "March 2026")
            #expect(!setup.viewModel.canGoNext)
        }
    }
    
    @Test func theLimitInJanuaryAndTheStepBackToDecember() throws {
        let setup = try setup(now: try date(2027, 1, 3, in: .fixed()))
        setup.run {
            #expect(setup.viewModel.monthTitle == "January 2027")
            #expect(!setup.viewModel.canGoNext)
            setup.viewModel.previousMonth()
            #expect(setup.viewModel.monthTitle == "December 2026")
            #expect(setup.viewModel.canGoNext)
            setup.viewModel.previousMonth()
            #expect(setup.viewModel.monthTitle == "November 2026")
            setup.viewModel.nextMonth()
            setup.viewModel.nextMonth()
            #expect(setup.viewModel.monthTitle == "January 2027")
            #expect(!setup.viewModel.canGoNext)
        }
    }
    
    @Test func theLimitInDecember() throws {
        let setup = try setup(now: try date(2026, 12, 31, 23, 59, 59, in: .fixed()))
        setup.run {
            #expect(setup.viewModel.monthTitle == "December 2026")
            setup.viewModel.nextMonth()
            #expect(setup.viewModel.monthTitle == "December 2026")
            #expect(setup.days().count == 31)
        }
    }
    
    @Test func goingBackWorksForYears() throws {
        let setup = try setup()
        setup.run {
            for _ in 0..<26 { setup.viewModel.previousMonth() }
            #expect(setup.viewModel.monthTitle == "January 2024")
            #expect(setup.days().count == 31)
        }
    }
    
    // MARK: Marks
    
    @Test func todayIsMarkedOnlyInTheCurrentMonth() throws {
        let setup = try setup()
        setup.run {
            let today = setup.days().filter(\.isToday)
            #expect(today.map(\.number) == [15])
            #expect(today.first?.label == "March 15, today")
            setup.viewModel.previousMonth()
            #expect(setup.days().allSatisfy { !$0.isToday })
        }
    }
    
    @Test func daysWithWorkoutsAreMarked() throws {
        let setup = try setup()
        try setup.finish(at: date(2026, 3, 15, 8, in: utc))
        try setup.finish(at: date(2026, 3, 15, 9, in: utc))
        try setup.finish(at: date(2026, 3, 2, 18, in: utc))
        try setup.finish(at: date(2026, 2, 27, 18, in: utc))
        setup.run {
            let marked = setup.days().filter { $0.workoutCount > 0 }
            #expect(marked.map(\.number) == [2, 15])
            #expect(marked.map(\.workoutCount) == [1, 2])
            #expect(marked.map(\.label) == ["March 2, 1 workout", "March 15, today, 2 workouts"])
            #expect(setup.days().first { $0.number == 3 }?.label == "March 3")
            setup.viewModel.previousMonth()
            #expect(setup.days().filter { $0.workoutCount > 0 }.map(\.number) == [27])
        }
    }
    
    @Test func markStaysWhenSeveralStatesCoincide() throws {
        let setup = try setup()
        try setup.finish(at: date(2026, 3, 15, 8, in: utc))
        setup.run {
            setup.viewModel.toggleDay(15)
            let day = setup.days().first { $0.number == 15 }
            #expect(day?.isToday == true)
            #expect(day?.isSelected == true)
            #expect(day?.workoutCount == 1)
        }
    }
    
    // MARK: Selection and filtering
    
    @Test func tappingADayShowsOnlyItsEntriesAndTappingAgainShowsTheMonth() throws {
        let setup = try setup()
        try setup.finish(at: date(2026, 3, 15, 8, in: utc))
        try setup.finish(at: date(2026, 3, 2, 18, in: utc))
        try setup.finish(at: date(2026, 2, 27, 18, in: utc))
        setup.run {
            #expect(setup.viewModel.entries.count == 2)
            setup.viewModel.toggleDay(2)
            #expect(setup.viewModel.entries.count == 1)
            #expect(setup.viewModel.sectionTitle == "Workouts on March 2")
            #expect(setup.days().first { $0.number == 2 }?.isSelected == true)
            setup.viewModel.toggleDay(2)
            #expect(setup.viewModel.entries.count == 2)
            #expect(setup.viewModel.sectionTitle == "Workouts in March 2026")
            #expect(setup.viewModel.selectedDay == nil)
        }
    }
    
    @Test func selectingAnotherDayReplacesTheSelection() throws {
        let setup = try setup()
        setup.run {
            setup.viewModel.toggleDay(2)
            setup.viewModel.toggleDay(20)
            #expect(setup.viewModel.selectedDay == 20)
            #expect(setup.days().filter(\.isSelected).map(\.number) == [20])
        }
    }
    
    @Test func anyDayCanBeTapped() throws {
        let setup = try setup()
        setup.run {
            setup.viewModel.toggleDay(31)
            #expect(setup.viewModel.selectedDay == 31)
            #expect(setup.viewModel.emptyText == "No workouts finished on March 31.")
            setup.viewModel.toggleDay(32)
            setup.viewModel.toggleDay(0)
            #expect(setup.viewModel.selectedDay == 31)
        }
    }
    
    @Test func changingMonthClearsTheSelection() throws {
        let setup = try setup()
        setup.run {
            setup.viewModel.toggleDay(10)
            setup.viewModel.previousMonth()
            #expect(setup.viewModel.selectedDay == nil)
            #expect(setup.days().allSatisfy { !$0.isSelected })
            setup.viewModel.toggleDay(10)
            setup.viewModel.nextMonth()
            #expect(setup.viewModel.selectedDay == nil)
        }
    }
    
    @Test func emptyTexts() throws {
        let setup = try setup()
        setup.run {
            #expect(setup.viewModel.entries.isEmpty)
            #expect(setup.viewModel.emptyText == "No workouts finished in March 2026.")
            setup.viewModel.toggleDay(1)
            #expect(setup.viewModel.emptyText == "No workouts finished on March 1.")
        }
    }
    
    // MARK: Entries
    
    @Test func entriesAreNewestFirstEvenIfTheyWereSavedInAnotherOrder() throws {
        let setup = try setup()
        try setup.finish(at: date(2026, 3, 10, 9, in: utc))
        try setup.finish(at: date(2026, 3, 12, 9, in: utc), builtIn("fight-pace"))
        try setup.finish(at: date(2026, 3, 11, 9, in: utc), builtIn("fight-pace"))
        try setup.finish(at: date(2026, 3, 14, 9, in: utc))
        setup.run {
            let rows = setup.viewModel.entries
            #expect(rows.count == 4)
            let newestFirst = setup.store.log.sorted { $0.finishedAt > $1.finishedAt }.map(\.id)
            #expect(rows.map(\.id) == newestFirst)
            #expect(setup.store.log.map(\.id) != newestFirst)
        }
    }
    
    @Test func entriesAtTheSameMomentKeepTheStoreOrder() throws {
        let setup = try setup()
        let moment = try date(2026, 3, 10, 9, in: utc)
        setup.finish(at: moment)
        try setup.finish(at: moment, builtIn("fight-pace"))
        setup.run {
            #expect(setup.viewModel.entries.map(\.id) == setup.store.log.map(\.id))
        }
    }
    
    @Test func anEntryShowsItsValuesInOneLabel() throws {
        let setup = try setup()
        try setup.finish(at: date(2026, 3, 14, 16, 5, in: setup.fake.calendar))
        setup.run {
            let row = setup.viewModel.entries[0]
            let entry = setup.store.log[0]
            #expect(row.name == entry.name)
            #expect(row.minutes == "\(entry.minutes) min")
            #expect(row.calories == "\(entry.calories) kcal")
            #expect(row.date.contains("4:05"))
            #expect(row.date.contains("14"))
            #expect(row.label == "\(row.name), \(row.minutes), \(row.calories), \(row.date)")
        }
    }
    
    @Test func dateAndTimeUseTheClocksCalendarAndTimeZone() throws {
        let newYork = try calendar(zone: "America/New_York")
        let setup = try setup(now: try date(2026, 3, 15, in: newYork), calendar: newYork)
        // 03:30 UTC on 1 March is still 28 February in New York
        let late = try date(2026, 3, 1, 3, 30, in: utc)
        let evening = try date(2026, 3, 14, 19, 30, in: newYork)
        setup.finish(at: late)
        setup.finish(at: evening)
        setup.run {
            let march = setup.viewModel.entries
            #expect(march.count == 1)
            #expect(march[0].date.contains("7:30"))
            #expect(march[0].date.contains("PM"))
            setup.viewModel.previousMonth()
            #expect(setup.viewModel.entries.count == 1)
            #expect(setup.viewModel.entries[0].date.contains("10:30"))
            #expect(setup.days().first { $0.number == 28 }?.workoutCount == 1)
        }
    }
    
    @Test func theRegionsOwnFormatIsUsed() throws {
        var german = try calendar()
        german.locale = Locale(identifier: "de_DE")
        let setup = try setup(calendar: german)
        try setup.finish(at: date(2026, 3, 14, 16, 5, in: german))
        setup.run {
            #expect(setup.viewModel.monthTitle == "März 2026")
            #expect(setup.viewModel.entries[0].date.contains("16:05"))
            #expect(setup.viewModel.weekdayTitles.first?.hasPrefix("MO") == true)
        }
    }
    
    @Test func midnightAtTheEndOfAMonthInANonUTCZone() throws {
        let newYork = try calendar(zone: "America/New_York")
        let setup = try setup(now: try date(2026, 3, 15, in: newYork), calendar: newYork)
        setup.finish(at: try date(2026, 2, 28, 23, 59, 59, in: newYork))
        setup.finish(at: try date(2026, 3, 1, 0, 0, 0, in: newYork))
        setup.run {
            #expect(setup.viewModel.entries.count == 1)
            #expect(setup.days().first { $0.number == 1 }?.workoutCount == 1)
            setup.viewModel.previousMonth()
            #expect(setup.viewModel.entries.count == 1)
            #expect(setup.days().first { $0.number == 28 }?.workoutCount == 1)
            setup.viewModel.toggleDay(28)
            #expect(setup.viewModel.entries.count == 1)
            setup.viewModel.toggleDay(1)
            #expect(setup.viewModel.entries.isEmpty)
        }
    }
    
    @Test func aDaylightSavingMonth() throws {
        let newYork = try calendar(zone: "America/New_York")
        let setup = try setup(now: try date(2026, 3, 20, in: newYork), calendar: newYork)
        setup.finish(at: try date(2026, 3, 7, 23, 30, in: newYork))
        setup.finish(at: try date(2026, 3, 8, 1, 30, in: newYork))
        setup.finish(at: try date(2026, 3, 8, 3, 30, in: newYork))
        setup.finish(at: try date(2026, 3, 9, 0, 15, in: newYork))
        setup.run {
            #expect(setup.days().count == 31)
            let counts = Dictionary(uniqueKeysWithValues: setup.days().map { ($0.number, $0.workoutCount) })
            #expect(counts[7] == 1)
            #expect(counts[8] == 2)
            #expect(counts[9] == 1)
            setup.viewModel.toggleDay(8)
            #expect(setup.viewModel.entries.count == 2)
        }
    }
    
    @Test func entriesKeepTheirValuesWhenTheWeightChangesOrARoutineIsDeleted() throws {
        let setup = try setup()
        setup.store.addRoutine(name: "Mine", exerciseIDs: [1, 2])
        let routine = try #require(setup.store.routines.first)
        setup.finish(at: try date(2026, 3, 14, 9, in: utc), .routine(routine))
        setup.finish(at: try date(2026, 3, 13, 9, in: utc))
        setup.run {
            let before = setup.viewModel.entries
            #expect(before.count == 2)
            setup.store.saveProfile(Profile(name: "Madison", weightKg: 120))
            setup.store.deleteRoutine(id: routine.id)
            #expect(setup.viewModel.entries == before)
            #expect(setup.viewModel.entries[0].name == "Mine")
        }
    }
    
    @Test func newEntriesAppearAtOnce() throws {
        let setup = try setup()
        setup.run {
            #expect(setup.viewModel.entries.isEmpty)
            setup.store.logFinished(setup.item)
            #expect(setup.viewModel.entries.count == 1)
            #expect(setup.days().first { $0.number == 15 }?.workoutCount == 1)
        }
    }
    
    // MARK: Time passing
    
    @Test func theNewMonthAndTheNewLimitAppearWithoutLosingTheMonthShown() throws {
        let setup = try setup()
        try setup.run {
            setup.viewModel.onAppear()
            setup.viewModel.previousMonth()
            #expect(setup.viewModel.monthTitle == "February 2026")
            
            setup.fake.now = try date(2026, 4, 2, in: utc)
            setup.appModel.send(.didBecomeActive)
            #expect(setup.viewModel.monthTitle == "February 2026")
            #expect(setup.viewModel.canGoNext)
            setup.viewModel.nextMonth()
            setup.viewModel.nextMonth()
            #expect(setup.viewModel.monthTitle == "April 2026")
            #expect(!setup.viewModel.canGoNext)
            #expect(setup.days().first(where: \.isToday)?.number == 2)
        }
    }
    
    @Test func thePresentMonthFollowsTheClockOnlyWhenTheViewModelRefreshes() throws {
        let setup = try setup()
        setup.run {
            setup.viewModel.onAppear()
            setup.fake.now = setup.fake.now.addingTimeInterval(5 * 86_400)
            #expect(setup.days().first(where: \.isToday)?.number == 15)
            setup.appModel.send(.willResignActive)
            #expect(setup.days().first(where: \.isToday)?.number == 15)
            setup.appModel.send(.didBecomeActive)
            #expect(setup.days().first(where: \.isToday)?.number == 20)
        }
    }
    
    @Test func theScreenAppearingAgainRefreshesAndKeepsTheSelection() throws {
        let setup = try setup()
        try setup.run {
            setup.viewModel.onAppear()
            setup.viewModel.toggleDay(4)
            setup.fake.now = try date(2026, 3, 16, in: utc)
            setup.viewModel.onAppear()
            #expect(setup.days().first(where: \.isToday)?.number == 16)
            #expect(setup.viewModel.selectedDay == 4)
            #expect(setup.viewModel.monthTitle == "March 2026")
        }
    }
    
    @Test func theViewModelListensOnlyOnce() throws {
        let setup = try setup()
        setup.run {
            setup.viewModel.onAppear()
            setup.viewModel.onAppear()
            setup.viewModel.onAppear()
            #expect(setup.viewModel.cancellables.count == 1)
        }
    }
    
    @Test func aClockThatMovesBackIntoAnEarlierMonthLimitsTheMonthShown() throws {
        let setup = try setup()
        try setup.run {
            setup.viewModel.onAppear()
            setup.fake.now = try date(2026, 2, 20, in: utc)
            setup.appModel.send(.didBecomeActive)
            #expect(setup.viewModel.monthTitle == "February 2026")
            #expect(!setup.viewModel.canGoNext)
        }
    }
    
    @Test func theMonthShownSurvivesATimeZoneChange() throws {
        let setup = try setup()
        try setup.run {
            setup.viewModel.onAppear()
            setup.viewModel.previousMonth()
            setup.fake.calendar = try calendar(zone: "America/Los_Angeles", firstWeekday: 2)
            setup.appModel.send(.didBecomeActive)
            #expect(setup.viewModel.monthTitle == "February 2026")
        }
    }
    
    // MARK: Other calendars
    
    @Test func aNonGregorianDeviceCalendarWorks() throws {
        let hebrew = try calendar(.hebrew, zone: "Asia/Jerusalem", firstWeekday: 1)
        let setup = try setup(now: try date(2026, 3, 15, in: Calendar(identifier: .gregorian)), calendar: hebrew)
        setup.finish(at: setup.fake.now)
        setup.run {
            setup.viewModel.onAppear()
            #expect(!setup.viewModel.monthTitle.isEmpty)
            #expect(setup.days().filter(\.isToday).count == 1)
            #expect(setup.viewModel.entries.count == 1)
            for _ in 0..<14 { setup.viewModel.previousMonth() }
            #expect(!setup.days().isEmpty)
            for _ in 0..<14 { setup.viewModel.nextMonth() }
            #expect(!setup.viewModel.canGoNext)
            #expect(setup.viewModel.entries.count == 1)
        }
    }
    
    // MARK: Events
    
    @Test func sendsItsEvents() throws {
        let setup = try setup()
        setup.run {
            var events: [LogViewModel<AppCoordinator.ScreenId>.Event] = []
            let cancellable = setup.viewModel.eventPublisher.sink { events.append($0) }
            setup.viewModel.openSearch()
            setup.viewModel.openProfile()
            #expect(events.count == 2)
            cancellable.cancel()
        }
    }
}
