//
//  AppDataStore.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation
import Observation

/// The user's data: routines, log, favorites and profile. Every change is saved at once.
///
/// Registered in `registerAll()`; get it with `@InjectableProperty private var store: AppDataStore`.
/// `@Observable`, so every screen that shows a value updates when it changes.
@Observable
final class AppDataStore {
    
    /// Newest first
    private(set) var routines: [Routine]
    /// Newest first
    private(set) var log: [LogEntry]
    /// Last added first
    private(set) var favorites: [Favorite]
    private(set) var profile: Profile
    
    @ObservationIgnored private let storage: StorageServiceProtocol
    @ObservationIgnored private let clock: AppClock
    
    /// Loads everything. Data that is missing or cannot be read is treated as empty.
    init(storage: StorageServiceProtocol, clock: AppClock) {
        self.storage = storage
        self.clock = clock
        routines = storage.load([Routine].self, from: .routines) ?? []
        log = storage.load([LogEntry].self, from: .log) ?? []
        favorites = storage.load([Favorite].self, from: .favorites) ?? []
        profile = storage.load(Profile.self, from: .profile) ?? Profile()
    }
    
    // MARK: - Routines
    
    /// Does nothing if the name or the list is empty.
    func addRoutine(name: String, exerciseIDs: [Int]) {
        let name = NameRule.cleaned(name)
        guard !name.isEmpty, !exerciseIDs.isEmpty else { return }
        let routine = Routine(id: UUID(), name: name, exerciseIDs: exerciseIDs, createdAt: clock.now())
        routines.insert(routine, at: 0)
        storage.save(routines, to: .routines)
    }
    
    /// The routine's log entries stay.
    func deleteRoutine(id: UUID) {
        routines.removeAll { $0.id == id }
        storage.save(routines, to: .routines)
    }
    
    // MARK: - Log
    
    func logFinished(_ item: WorkoutItem) {
        let entry = LogEntry(
            id: UUID(),
            name: item.name,
            minutes: item.minutes,
            calories: calories(item.exercises),
            finishedAt: clock.now()
        )
        log.insert(entry, at: 0)
        storage.save(log, to: .log)
    }
    
    // MARK: - Favorites
    
    func isFavorite(_ favorite: Favorite) -> Bool {
        favorites.contains(favorite)
    }
    
    func toggleFavorite(_ favorite: Favorite) {
        if isFavorite(favorite) {
            favorites.removeAll { $0 == favorite }
        } else {
            favorites.insert(favorite, at: 0)
        }
        storage.save(favorites, to: .favorites)
    }
    
    // MARK: - Profile
    
    func saveProfile(_ profile: Profile) {
        self.profile = Profile(name: NameRule.cleaned(profile.name), weightKg: profile.weightKg)
        storage.save(self.profile, to: .profile)
    }
    
    /// Calories for the weight in the profile.
    func calories(_ exercises: [Exercise]) -> Int {
        Calories.estimate(exercises, weightKg: profile.weightKg)
    }
}
