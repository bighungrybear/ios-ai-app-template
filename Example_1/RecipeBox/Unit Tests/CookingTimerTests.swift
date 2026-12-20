//
//  CookingTimerTests.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// The countdown of a cooking step, with a clock the tests move by hand.

import Foundation
import Testing
@testable import RecipeBox

/// A clock that only moves when a test moves it
@MainActor
final class TestClock {
    private(set) var now = Date(timeIntervalSinceReferenceDate: 800_000_000)
    
    func advance(by seconds: TimeInterval) {
        now += seconds
    }
}

@MainActor
struct CookingTimerTests {
    
    private let clock = TestClock()
    private let timer: CookingTimer
    
    init() {
        let clock = clock
        timer = CookingTimer(seconds: 60, now: { clock.now })
    }
    
    @Test func waitsAtTheFullLengthUntilStarted() {
        clock.advance(by: 100)
        #expect(timer.phase == .ready)
        #expect(timer.remaining == 60)
        #expect(timer.endDate == nil)
    }
    
    @Test func countsDownFromStart() {
        timer.start()
        #expect(timer.phase == .running)
        #expect(timer.remaining == 60)
        #expect(timer.endDate == clock.now + 60)
        
        clock.advance(by: 15)
        #expect(timer.remaining == 45)
    }
    
    @Test func startingARunningTimerChangesNothing() {
        timer.start()
        clock.advance(by: 15)
        timer.start()
        #expect(timer.remaining == 45)
    }
    
    @Test func pauseKeepsTheTimeAndStartContinues() {
        timer.start()
        clock.advance(by: 15)
        timer.pause()
        clock.advance(by: 1000)
        #expect(timer.phase == .paused)
        #expect(timer.remaining == 45)
        
        timer.start()
        clock.advance(by: 5)
        #expect(timer.phase == .running)
        #expect(timer.remaining == 40)
    }
    
    @Test func resetGoesBackToTheFullLength() {
        timer.start()
        clock.advance(by: 15)
        timer.reset()
        clock.advance(by: 15)
        #expect(timer.phase == .ready)
        #expect(timer.remaining == 60)
        
        timer.start()
        timer.pause()
        timer.reset()
        #expect(timer.phase == .ready)
    }
    
    @Test func finishesAtTheEndDate() {
        timer.start()
        clock.advance(by: 59)
        #expect(timer.phase == .running)
        clock.advance(by: 1)
        #expect(timer.phase == .finished)
        #expect(timer.remaining == 0)
    }
    
    /// The app was in the background: nothing ran between the start and long after the end
    @Test func isFinishedWhenReadLongAfterTheEnd() {
        timer.start()
        clock.advance(by: 3600)
        #expect(timer.phase == .finished)
        #expect(timer.remaining == 0)
    }
    
    @Test func aFinishedTimerCanOnlyBeReset() {
        timer.start()
        clock.advance(by: 60)
        timer.pause()
        timer.start()
        #expect(timer.phase == .finished)
        
        timer.reset()
        #expect(timer.phase == .ready)
    }
    
    @Test func neverShowsMoreThanTheFullLength() {
        timer.start()
        clock.advance(by: -500)
        #expect(timer.remaining == 60)
    }
}
