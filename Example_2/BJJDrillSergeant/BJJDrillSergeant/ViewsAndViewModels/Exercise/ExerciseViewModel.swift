//
//  ExerciseViewModel.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI
import Combine

/// One exercise.
@Observable
final class ExerciseViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    
    /// This screen opens no other screen
    enum Event {}
    
    // MARK: - Properties
    
    let screenId: ScreenId
    let exercise: Exercise
    
    var eventSubject = PassthroughSubject<Event, Never>()
    var cancellables = Set<AnyCancellable>()
    
    @ObservationIgnored
    @InjectableProperty private var store: AppDataStore
    
    @ObservationIgnored
    @InjectableProperty private var videoOpener: VideoOpenerProtocol
    
    // MARK: - Init
    
    init(screenId: ScreenId, exercise: Exercise) {
        self.screenId = screenId
        self.exercise = exercise
    }
    
    // MARK: - Display
    
    var caloriesText: String { Format.calories(store.calories([exercise])) }
    var minutesText: String { Format.minutes(exercise.minutes) }
    var isFavorite: Bool { store.isFavorite(.exercise(exercise.id)) }
    
    func toggleFavorite() {
        store.toggleFavorite(.exercise(exercise.id))
    }
    
    // MARK: - Public API
    
    /// Opens the video in YouTube, or in the browser if YouTube is not installed.
    func openVideo() {
        videoOpener.open(exercise.videoURL)
    }
}
