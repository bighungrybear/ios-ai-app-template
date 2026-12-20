//
//  CookingTimer.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// The countdown of one cooking step.

import Foundation

/// A countdown that keeps the date it ends, not the seconds that have passed, so it is right after
/// the app was in the background.
///
/// Nothing here changes while time passes: `phase` and `remaining` read the clock every time they
/// are used. A view that shows them must be redrawn over time, see `CookingTimerView`.
@Observable
final class CookingTimer {
    
    // MARK: - Types
    
    enum Phase {
        case ready
        case running
        case paused
        case finished
    }
    
    private enum State {
        case ready
        case running(until: Date)
        case paused(remaining: TimeInterval)
    }
    
    // MARK: - Properties
    
    /// The full length
    let duration: TimeInterval
    
    private var state: State = .ready
    
    @ObservationIgnored
    private let now: () -> Date
    
    var phase: Phase {
        switch state {
        case .ready: .ready
        case .running: remaining > 0 ? .running : .finished
        case .paused: .paused
        }
    }
    
    /// Seconds left, from `duration` down to 0
    var remaining: TimeInterval {
        switch state {
        case .ready: duration
        // At most the duration, in case the device's clock is set back
        case .running(let endDate): min(max(endDate.timeIntervalSince(now()), 0), duration)
        case .paused(let remaining): remaining
        }
    }
    
    /// When the countdown ends. `nil` when it is not counting down
    var endDate: Date? {
        if case .running(let endDate) = state { return endDate }
        return nil
    }
    
    // MARK: - Init
    
    /// - Parameters:
    ///   - seconds: The full length.
    ///   - now: The clock. Tests pass their own.
    init(seconds: Int, now: @escaping () -> Date = { Date() }) {
        self.duration = TimeInterval(seconds)
        self.now = now
    }
    
    // MARK: - Public API
    
    /// Start, or continue after a pause
    func start() {
        switch phase {
        case .ready, .paused: state = .running(until: now().addingTimeInterval(remaining))
        case .running, .finished: break
        }
    }
    
    func pause() {
        guard phase == .running else { return }
        state = .paused(remaining: remaining)
    }
    
    /// Stop and go back to the full length
    func reset() {
        state = .ready
    }
}
