//
//  ProfileViewModel.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI
import Combine

/// The user's name and numbers.
@Observable
final class ProfileViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {

    /// What this screen asks its coordinator to do
    enum Event {
        case openEditProfile
        case openFavorites
    }

    // MARK: - Properties

    let screenId: ScreenId

    var eventSubject = PassthroughSubject<Event, Never>()
    var cancellables = Set<AnyCancellable>()

    @ObservationIgnored private let unit: WeightUnit
    @ObservationIgnored private let locale: Locale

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
    }

    // MARK: - Public API

    /// The name, or "Your profile" if there is none
    var title: String {
        let name = store.profile.name
        return name.isEmpty ? "Your profile" : name
    }

    /// The first letter of the name in capitals, or nil for a person symbol
    var initial: String? {
        guard let first = store.profile.name.trimmingCharacters(in: .whitespacesAndNewlines).first else { return nil }
        // "ß" becomes "SS": keep one character
        return String(first).uppercased().first.map(String.init)
    }

    /// "75 kg" or "–"
    var weight: String {
        WeightText.shown(kg: store.profile.weightKg, unit: unit, locale: locale)
    }

    var hasWeight: Bool {
        store.profile.weightKg != nil
    }

    /// All workouts in the log
    var workoutsFinished: Int {
        store.log.count
    }

    /// The minutes of all workouts in the log
    var minutesTrained: String {
        Format.minutes(store.log.reduce(0) { $0 + $1.minutes })
    }

    func openEditProfile() {
        eventSubject.send(.openEditProfile)
    }

    func openFavorites() {
        eventSubject.send(.openFavorites)
    }
}
