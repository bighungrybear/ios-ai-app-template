//
//  AppClock.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation

/// The current time and calendar. Tests pass in fixed ones.
nonisolated struct AppClock {
    var now: () -> Date
    var calendar: () -> Calendar
    
    static var live: AppClock {
        AppClock(now: { Date() }, calendar: { .autoupdatingCurrent })
    }
}
