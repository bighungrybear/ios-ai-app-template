//
//  TestSupport.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// Fakes and helpers shared by the unit tests. For storage, use the app's InMemoryStorageService.

import Foundation
@testable import BJJDrillSergeant

/// A clock that stands still until a test moves it. Pass `clock` to the code under test.
@MainActor
final class FakeClock {
    var now: Date
    var calendar: Calendar
    
    /// 15 March 2026, 12:00 UTC; weeks start on Monday
    init(now: Date = Date(timeIntervalSince1970: 1_773_576_000), calendar: Calendar = .fixed()) {
        self.now = now
        self.calendar = calendar
    }
    
    var clock: AppClock {
        AppClock(now: { self.now }, calendar: { self.calendar })
    }
}

extension Calendar {
    /// A calendar that does not depend on the device
    static func fixed(firstWeekday: Int = 2) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "en_US_POSIX")
        calendar.timeZone = .gmt
        calendar.firstWeekday = firstWeekday
        return calendar
    }
}

/// Remembers the links it was asked to open
@MainActor
final class FakeVideoOpener: VideoOpenerProtocol {
    private(set) var opened: [URL] = []
    
    func open(_ url: URL) {
        opened.append(url)
    }
}

/// A store that saves in memory
@MainActor
func makeStore(
    storage: StorageServiceProtocol? = nil, clock: FakeClock? = nil
) -> AppDataStore {
    AppDataStore(storage: storage ?? InMemoryStorageService(), clock: (clock ?? FakeClock()).clock)
}

/// The built-in workout with this id
func builtIn(_ id: String) throws -> WorkoutItem {
    guard let workout = Catalog.workout(id: id) else { throw CocoaError(.coderValueNotFound) }
    return .builtIn(workout)
}
