//
//  EditProfileViewModel.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI
import Combine

/// Changes the name and the weight.
@Observable
final class EditProfileViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {

    /// What this screen asks its coordinator to do
    enum Event {
        case finished
    }

    // MARK: - Properties

    let screenId: ScreenId

    var eventSubject = PassthroughSubject<Event, Never>()
    var cancellables = Set<AnyCancellable>()

    var name = ""
    
    /// The weight in the user's unit, as typed
    var weightText = ""
    
    let unit: WeightUnit
    
    @ObservationIgnored private let locale: Locale
    @ObservationIgnored private var startText = ""
    @ObservationIgnored private var startWeightKg: Double?
    
    @ObservationIgnored
    @InjectableProperty private var store: AppDataStore
    
    // MARK: - Init

    init(
        screenId: ScreenId,
        unit: WeightUnit = WeightUnit(locale: .autoupdatingCurrent),
        locale: Locale = .autoupdatingCurrent
    ) {
        self.screenId = screenId
        self.unit = unit
        self.locale = locale
        let profile = store.profile
        name = profile.name
        startWeightKg = profile.weightKg
        startText = profile.weightKg.map { WeightText.number(kg: $0, unit: unit, locale: locale) } ?? ""
        weightText = startText
    }
    
    // MARK: - Public API
    
    /// Whether the weight text is still the one shown at the start. Then the stored weight is kept exactly.
    private var isWeightUnchanged: Bool {
        weightText == startText
    }
    
    private var typedWeight: WeightText.Entry {
        WeightText.entry(weightText, locale: locale)
    }
    
    var isWeightValid: Bool {
        if isWeightUnchanged { return true }
        switch typedWeight {
        case .empty: return true
        case .value(let value): return WeightText.isInRange(value, unit: unit)
        case .invalid: return false
        }
    }
    
    var canSave: Bool {
        isWeightValid
    }
    
    var weightTitle: String {
        "Weight (\(unit.symbol))"
    }
    
    var weightHint: String {
        "Enter a weight from \(WeightText.rangeText(unit: unit)), or leave it empty."
    }
    
    /// Keeps the name within the limit while the user types or pastes. It counts characters,
    /// so an emoji or a letter with an accent is never cut, and it leaves shorter text alone.
    /// The screen calls it when the name changes.
    func limitName() {
        if name.count > NameRule.limit {
            name = String(name.prefix(NameRule.limit))
        }
    }
    
    func save() {
        guard canSave else { return }
        var weightKg = startWeightKg
        if !isWeightUnchanged {
            if case .value(let value) = typedWeight {
                weightKg = unit.toKg(value)
            } else {
                weightKg = nil
            }
        }
        store.saveProfile(Profile(name: name, weightKg: weightKg))
        eventSubject.send(.finished)
    }
}
