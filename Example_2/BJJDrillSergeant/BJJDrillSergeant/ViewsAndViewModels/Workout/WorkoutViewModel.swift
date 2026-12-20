//
//  WorkoutViewModel.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI
import Combine

/// One workout or routine with its exercises.
@Observable
final class WorkoutViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    
    /// What this screen asks its coordinator to do
    enum Event {
        case openExercise(Exercise)
    }
    
    // MARK: - Properties
    
    let screenId: ScreenId
    let item: WorkoutItem
    
    var eventSubject = PassthroughSubject<Event, Never>()
    var cancellables = Set<AnyCancellable>()
    
    /// Whether "Saved to your log" is on screen
    private(set) var isSavedShown = false
    
    @ObservationIgnored private var lastFinish: Date?
    @ObservationIgnored private var hideTask: Task<Void, Never>?
    
    @ObservationIgnored
    @InjectableProperty private var store: AppDataStore
    
    @ObservationIgnored
    @InjectableProperty private var clock: AppClock
    
    // MARK: - Init
    
    init(screenId: ScreenId, item: WorkoutItem) {
        self.screenId = screenId
        self.item = item
    }
    
    // MARK: - Display
    
    private var workout: Workout? {
        guard case .builtIn(let workout) = item else { return nil }
        return workout
    }
    
    var name: String { item.name }
    var exercises: [Exercise] { item.exercises }
    var minutesText: String { Format.minutes(item.minutes) }
    var caloriesText: String { Format.calories(store.calories(item.exercises)) }
    
    /// Only built-in workouts have a level, a summary, a cover and a star.
    var levelTitle: String? { workout?.level.title }
    var summary: String? { workout?.summary }
    var coverImageName: String? { workout?.imageName }
    
    /// A routine shows its first exercise's picture instead of a cover.
    var firstExercise: Exercise? { item.exercises.first }
    
    var starID: String? {
        workout.map { "star.workout.\($0.id)" }
    }
    
    var isFavorite: Bool? {
        workout.map { store.isFavorite(.workout($0.id)) }
    }
    
    func toggleFavorite() {
        guard let workout else { return }
        store.toggleFavorite(.workout(workout.id))
    }
    
    func rowLabel(_ exercise: Exercise) -> String {
        "\(exercise.name), \(exercise.amount), \(Format.minutes(exercise.minutes))"
    }
    
    // MARK: - Public API
    
    /// Logs the workout. A tap less than a second after the last counted one is ignored.
    /// If the clock was moved back, the tap counts.
    func finish() {
        let now = clock.now()
        if let lastFinish, now >= lastFinish, now.timeIntervalSince(lastFinish) < 1 {
            return
        }
        lastFinish = now
        store.logFinished(item)
        showSaved()
    }
    
    private func showSaved() {
        isSavedShown = true
        AccessibilityNotification.Announcement("Saved to your log").post()
        hideTask?.cancel()
        hideTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled else { return }
            self?.isSavedShown = false
        }
    }
    
    func openExercise(_ exercise: Exercise) {
        eventSubject.send(.openExercise(exercise))
    }
}
