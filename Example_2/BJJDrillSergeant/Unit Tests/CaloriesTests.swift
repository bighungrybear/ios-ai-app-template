//
//  CaloriesTests.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// Minutes, calories, weight units and the name rule

import Foundation
import Testing
@testable import BJJDrillSergeant

struct CaloriesTests {
    
    private func exercise(minutes: Int, intensity: Int) -> Exercise {
        Exercise(
            id: 99, name: "", amount: "", minutes: minutes, intensity: intensity, summary: "",
            videoID: "", channel: "", shape: .tall, sideBar: 0
        )
    }
    
    @Test(arguments: [("mat-basics", 95), ("pass-and-defend", 170), ("fight-pace", 235)])
    func examplesOfTheSpec(id: String, calories: Int) throws {
        let item = try builtIn(id)
        #expect(Calories.estimate(item.exercises, weightKg: nil) == calories)
        #expect(Calories.estimate(item.exercises, weightKg: 75) == calories)
    }
    
    @Test func roundsToTheNearestFiveWithHalvesUp() {
        // 1 x 60 minutes: the result before rounding is the weight
        let hour = [exercise(minutes: 60, intensity: 1)]
        #expect(Calories.estimate(hour, weightKg: 72.4) == 70)
        #expect(Calories.estimate(hour, weightKg: 72.5) == 75)
        #expect(Calories.estimate(hour, weightKg: 77.5) == 80)
    }
    
    @Test func addsUpBeforeRounding() {
        // 2.4 each: 0 if rounded one by one, 4.8 together
        let exercises = [exercise(minutes: 4, intensity: 1), exercise(minutes: 4, intensity: 1)]
        #expect(Calories.estimate(exercises, weightKg: 36) == 5)
        #expect(Calories.estimate([], weightKg: 75) == 0)
    }
    
    @Test func minutesAreTheSumOfTheExercises() throws {
        let minutes = Catalog.workouts.map { WorkoutItem.builtIn($0).minutes }
        #expect(minutes == [15, 12, 15, 19, 16, 20])
        let routine = Routine(id: UUID(), name: "Mine", exerciseIDs: [12, 99, 4], createdAt: .distantPast)
        #expect(routine.exercises.map(\.id) == [12, 4])
        #expect(WorkoutItem.routine(routine).minutes == 12)
    }
    
    @Test func formats() {
        #expect(Format.minutes(15) == "15 min")
        #expect(Format.calories(95) == "95 kcal")
    }
    
    @Test func onlyTheUSSystemUsesPounds() {
        #expect(WeightUnit(locale: Locale(identifier: "en_US")) == .pounds)
        #expect(WeightUnit(locale: Locale(identifier: "en_GB")) == .kilograms)
        #expect(WeightUnit(locale: Locale(identifier: "de_DE")) == .kilograms)
        #expect(WeightUnit(locale: Locale(identifier: "en_US@measure=metric")) == .kilograms)
        #expect(WeightUnit.pounds.symbol == "lb")
        #expect(WeightUnit.kilograms.symbol == "kg")
    }
    
    @Test func convertsPounds() {
        #expect(abs(WeightUnit.pounds.toKg(165) - 74.84274105) < 1e-9)
        #expect(abs(WeightUnit.pounds.fromKg(75) - 165.34669664) < 1e-6)
        #expect(WeightUnit.kilograms.toKg(75.5) == 75.5)
        #expect(WeightUnit.kilograms.fromKg(75.5) == 75.5)
    }
    
    @Test func weightRangeIncludesItsEnds() {
        #expect(Profile.weightRange.contains(30))
        #expect(Profile.weightRange.contains(250))
        #expect(!Profile.weightRange.contains(29.9))
        #expect(!Profile.weightRange.contains(250.1))
        #expect(!Profile.weightRange.contains(WeightUnit.pounds.toKg(66)))
        #expect(Profile.weightRange.contains(WeightUnit.pounds.toKg(67)))
    }
    
    @Test func namesAreTrimmedAndLimited() {
        #expect(NameRule.cleaned("  My routine \n") == "My routine")
        #expect(NameRule.cleaned(" \n ") == "")
        #expect(NameRule.cleaned(String(repeating: "a", count: 40)).count == 40)
        #expect(NameRule.cleaned(String(repeating: "é", count: 41)).count == 40)
        // The cut falls right after a space
        #expect(NameRule.cleaned(String(repeating: "a", count: 39) + " bc") == String(repeating: "a", count: 39))
    }
}
