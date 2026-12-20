//
//  ProfileTests.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Combine
import Foundation
import Testing
@testable import BJJDrillSergeant

private typealias Screen = AppCoordinator.ScreenId
private let english = Locale(identifier: "en_US")
private let german = Locale(identifier: "de_DE")

// MARK: - Weight text

struct WeightTextTests {
    
    @Test func showsOneDecimalAtMost() {
        #expect(WeightText.shown(kg: 75, unit: .kilograms, locale: english) == "75 kg")
        #expect(WeightText.shown(kg: 75.25, unit: .kilograms, locale: english) == "75.3 kg")
        #expect(WeightText.shown(kg: 75.04, unit: .kilograms, locale: english) == "75 kg")
        #expect(WeightText.shown(kg: 75, unit: .pounds, locale: english) == "165.3 lb")
        #expect(WeightText.shown(kg: 74.8427, unit: .pounds, locale: english) == "165 lb")
    }
    
    @Test func usesTheRegionsDecimalSeparator() {
        #expect(WeightText.shown(kg: 75.5, unit: .kilograms, locale: german) == "75,5 kg")
        #expect(WeightText.shown(kg: 1234.5, unit: .kilograms, locale: english) == "1234.5 kg")
    }
    
    @Test func noWeightShowsADash() {
        #expect(WeightText.shown(kg: nil, unit: .kilograms, locale: english) == "–")
    }
    
    @Test func readsNumbers() {
        #expect(WeightText.entry("75", locale: english) == .value(75))
        #expect(WeightText.entry("75.5", locale: english) == .value(75.5))
        #expect(WeightText.entry(" 75.5 ", locale: english) == .value(75.5))
        #expect(WeightText.entry(".5", locale: english) == .value(0.5))
    }
    
    @Test func readsADecimalCommaAndAPointInAnyRegion() {
        #expect(WeightText.entry("75,5", locale: german) == .value(75.5))
        #expect(WeightText.entry("75.5", locale: german) == .value(75.5))
        #expect(WeightText.entry("75,5", locale: english) == .invalid)
    }
    
    @Test func anEmptyTextIsNoWeight() {
        #expect(WeightText.entry("", locale: english) == .empty)
        #expect(WeightText.entry("   ", locale: english) == .empty)
    }
    
    @Test(arguments: ["abc", "1e2", "nan", "inf", "-80", "+80", "7 5", "75,5,5", "7.5.5", ".", ",", "0x10", "1_0", "Ⅳ", "½"])
    func rejectsEverythingThatIsNotANumber(text: String) {
        #expect(WeightText.entry(text, locale: german) == .invalid)
    }
    
    @Test func readsDigitsOfOtherScripts() {
        #expect(WeightText.entry("٧٥", locale: Locale(identifier: "ar_EG")) == .value(75))
    }
    
    @Test func theRangeIsCheckedAfterConversion() {
        // Kilograms: the limits are valid, just outside is not
        #expect(WeightText.isInRange(30, unit: .kilograms))
        #expect(WeightText.isInRange(250, unit: .kilograms))
        #expect(!WeightText.isInRange(29.9, unit: .kilograms))
        #expect(!WeightText.isInRange(250.1, unit: .kilograms))
        // Pounds: 30 kg is 66.14 lb and 250 kg is 551.16 lb
        #expect(WeightText.isInRange(66.2, unit: .pounds))
        #expect(!WeightText.isInRange(66.1, unit: .pounds))
        #expect(WeightText.isInRange(551.1, unit: .pounds))
        #expect(!WeightText.isInRange(551.2, unit: .pounds))
    }
    
    @Test func theHintRangeIsInTheUnitAndEveryNumberInItIsValid() {
        #expect(WeightText.rangeText(unit: .kilograms) == "30 to 250 kg")
        #expect(WeightText.rangeText(unit: .pounds) == "67 to 551 lb")
        #expect(WeightText.isInRange(67, unit: .pounds))
        #expect(WeightText.isInRange(551, unit: .pounds))
    }
}

// MARK: - Profile screen

@MainActor
struct ProfileViewModelTests {
    
    private typealias Model = ProfileViewModel<Screen>
    
    private func withModel(
        unit: WeightUnit = .kilograms, locale: Locale = english,
        perform body: (Model, AppDataStore) throws -> Void
    ) rethrows {
        let container = InjectableContainer.makePreview()
        let store = container.resolve(AppDataStore.self)
        try InjectableContainer.withContainer(container) {
            try body(Model(screenId: .profile, unit: unit, locale: locale), store)
        }
    }
    
    @Test func anEmptyProfileHasNothingSet() {
        withModel { model, _ in
            #expect(model.title == "Your profile")
            #expect(model.initial == nil)
            #expect(model.weight == "–")
            #expect(!model.hasWeight)
            #expect(model.workoutsFinished == 0)
            #expect(model.minutesTrained == "0 min")
        }
    }
    
    @Test func showsTheNameAndTheWeightInTheUnit() {
        withModel { model, store in
            store.saveProfile(Profile(name: "Ana", weightKg: 75))
            #expect(model.title == "Ana")
            #expect(model.weight == "75 kg")
            #expect(model.hasWeight)
        }
        withModel(unit: .pounds) { model, store in
            store.saveProfile(Profile(name: "Ana", weightKg: 75))
            #expect(model.weight == "165.3 lb")
        }
    }
    
    @Test func theNumbersComeFromTheWholeLog() throws {
        try withModel { model, store in
            let matBasics = try builtIn("mat-basics")
            let fightPace = try builtIn("fight-pace")
            store.logFinished(matBasics)
            store.logFinished(matBasics)
            store.logFinished(fightPace)
            #expect(model.workoutsFinished == 3)
            #expect(model.minutesTrained == "\(matBasics.minutes * 2 + fightPace.minutes) min")
        }
    }
    
    @Test func theLogStaysWhenARoutineIsDeleted() throws {
        try withModel { model, store in
            store.addRoutine(name: "Mine", exerciseIDs: [1, 2])
            let routine = try #require(store.routines.first)
            store.logFinished(.routine(routine))
            store.deleteRoutine(id: routine.id)
            #expect(model.workoutsFinished == 1)
            #expect(model.minutesTrained == "10 min")
        }
    }
    
    @Test(arguments: [
        ("madison", "M"), ("  ana", "A"), ("Émile", "É"), ("élan", "É"), ("ß", "S"), ("😀 Fun", "😀"),
        ("👨‍👩‍👧 Family", "👨‍👩‍👧"), ("🇩🇪 Berlin", "🇩🇪"), ("é", "É"), ("李", "李"),
    ])
    func theCircleShowsTheFirstLetter(name: String, expected: String) {
        withModel { model, store in
            store.saveProfile(Profile(name: name, weightKg: nil))
            #expect(model.initial == expected)
        }
    }
    
    @Test func theEventsAreSent() {
        withModel { model, _ in
            var events: [String] = []
            let cancellable = model.eventSubject.sink { event in
                switch event {
                case .openEditProfile: events.append("edit")
                case .openFavorites: events.append("favorites")
                }
            }
            model.openEditProfile()
            model.openFavorites()
            #expect(events == ["edit", "favorites"])
            cancellable.cancel()
        }
    }
}

// MARK: - Edit profile

@MainActor
struct EditProfileViewModelTests {
    
    private typealias Model = EditProfileViewModel<Screen>
    
    private func withModel(
        _ profile: Profile = Profile(), unit: WeightUnit = .kilograms, locale: Locale = english,
        perform body: (Model, AppDataStore) throws -> Void
    ) rethrows {
        let container = InjectableContainer.makePreview()
        let store = container.resolve(AppDataStore.self)
        store.saveProfile(profile)
        try InjectableContainer.withContainer(container) {
            try body(Model(screenId: .editProfile, unit: unit, locale: locale), store)
        }
    }
    
    @Test func startsWithTheStoredValuesInTheUnit() {
        withModel(Profile(name: "Ana", weightKg: 75.25)) { model, _ in
            #expect(model.name == "Ana")
            #expect(model.weightText == "75.3")
            #expect(model.weightTitle == "Weight (kg)")
        }
        withModel(Profile(name: "Ana", weightKg: 75), unit: .pounds) { model, _ in
            #expect(model.weightText == "165.3")
            #expect(model.weightTitle == "Weight (lb)")
        }
        withModel { model, _ in
            #expect(model.name.isEmpty)
            #expect(model.weightText.isEmpty)
        }
    }
    
    @Test func theNameIsCutToFortyCharactersWhileTyping() {
        withModel { model, _ in
            model.name = String(repeating: "a", count: 39)
            model.limitName()
            #expect(model.name.count == 39)
            model.name = String(repeating: "a", count: 40)
            model.limitName()
            #expect(model.name.count == 40)
            model.name = String(repeating: "a", count: 41)
            model.limitName()
            #expect(model.name == String(repeating: "a", count: 40))
        }
    }
    
    @Test func cuttingTheNameNeverSplitsAComposedCharacter() {
        withModel { model, _ in
            let family = "👨‍👩‍👧"
            let accented = "e\u{301}"
            model.name = String(repeating: "x", count: 39) + family + "tail"
            model.limitName()
            #expect(model.name == String(repeating: "x", count: 39) + family)
            model.name = String(repeating: "x", count: 39) + accented + "tail"
            model.limitName()
            #expect(model.name == String(repeating: "x", count: 39) + accented)
            model.name = String(repeating: family, count: 45)
            model.limitName()
            #expect(model.name == String(repeating: family, count: 40))
        }
    }
    
    @Test(arguments: [(30.0, true), (250.0, true), (29.9, false), (250.1, false), (75.5, true), (0.0, false)])
    func kilogramLimits(value: Double, isValid: Bool) {
        withModel { model, _ in
            model.weightText = "\(value)"
            #expect(model.isWeightValid == isValid)
            #expect(model.canSave == isValid)
        }
    }
    
    @Test(arguments: [("66.2", true), ("66.1", false), ("551.1", true), ("551.2", false), ("165", true), ("67", true)])
    func poundLimits(text: String, isValid: Bool) {
        withModel(unit: .pounds) { model, _ in
            model.weightText = text
            #expect(model.isWeightValid == isValid)
        }
    }
    
    @Test func aDecimalCommaIsAccepted() {
        withModel(locale: german) { model, store in
            model.weightText = "75,5"
            #expect(model.isWeightValid)
            model.save()
            #expect(store.profile.weightKg == 75.5)
        }
    }
    
    @Test(arguments: ["abc", "1e2", "nan", "-80", "inf", "7 5", "1,2,3"])
    func textThatIsNotANumberCannotBeSaved(text: String) {
        withModel(Profile(name: "Ana", weightKg: 75), locale: german) { model, store in
            model.weightText = text
            #expect(!model.isWeightValid)
            #expect(!model.canSave)
            model.save()
            #expect(store.profile == Profile(name: "Ana", weightKg: 75))
        }
    }
    
    @Test func theHintNamesTheRangeInTheUnit() {
        withModel { model, _ in
            #expect(model.weightHint.contains("30 to 250 kg"))
        }
        withModel(unit: .pounds) { model, _ in
            #expect(model.weightHint.contains("67 to 551 lb"))
        }
    }
    
    @Test func anEmptyWeightMeansNoWeight() {
        withModel(Profile(name: "Ana", weightKg: 75)) { model, store in
            model.weightText = ""
            #expect(model.canSave)
            model.save()
            #expect(store.profile == Profile(name: "Ana", weightKg: nil))
        }
        withModel { model, store in
            model.weightText = "   "
            #expect(model.canSave)
            model.save()
            #expect(store.profile.weightKg == nil)
        }
    }
    
    @Test func poundsAreSavedAsKilograms() {
        withModel(unit: .pounds) { model, store in
            model.weightText = "165"
            model.save()
            let kg = store.profile.weightKg
            #expect(abs((kg ?? 0) - 165 * 0.45359237) < 0.000001)
        }
    }
    
    @Test func anUnchangedWeightIsKeptExactly() {
        // 75.123 shows as "75.1" and 74.8427 kg as "165" lb: saving without touching the field keeps both
        withModel(Profile(name: "Ana", weightKg: 75.123)) { model, store in
            model.name = "Ana B"
            model.save()
            #expect(store.profile == Profile(name: "Ana B", weightKg: 75.123))
        }
        withModel(Profile(name: "", weightKg: 74.8427), unit: .pounds) { model, store in
            model.save()
            #expect(store.profile.weightKg == 74.8427)
        }
    }
    
    @Test func aWeightThatIsTypedAgainIsTheNewValue() {
        withModel(Profile(name: "", weightKg: 75.123)) { model, store in
            model.weightText = "75.2"
            model.save()
            #expect(store.profile.weightKg == 75.2)
        }
    }
    
    @Test func savingSendsFinishedOnceAndTrimsTheName() {
        withModel { model, store in
            var finished = 0
            let cancellable = model.eventSubject.sink { _ in finished += 1 }
            model.name = "  Ana  "
            model.save()
            #expect(finished == 1)
            #expect(store.profile.name == "Ana")
            cancellable.cancel()
        }
    }
    
    @Test func leavingWithoutSavingChangesNothing() {
        withModel(Profile(name: "Ana", weightKg: 75)) { model, store in
            model.name = "Changed"
            model.weightText = "99"
            #expect(store.profile == Profile(name: "Ana", weightKg: 75))
        }
    }
    
    @Test func savingChangesCaloriesButNotTheLog() throws {
        try withModel(Profile(name: "Ana", weightKg: 75)) { model, store in
            let item = try builtIn("mat-basics")
            store.logFinished(item)
            let entries = store.log
            #expect(store.calories(item.exercises) == 95)
            
            model.weightText = "100"
            model.save()
            
            #expect(store.calories(item.exercises) == 125)
            #expect(store.log == entries)
            #expect(store.log.first?.calories == 95)
        }
    }
}
