//
//  HomeViewModel.swift
//  BasicTemplate
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// The root screen: an example of shared in-memory data and a saved setting.

import SwiftUI
import Combine

@Observable
final class HomeViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    
    /// What this screen asks its coordinator to do. Add cases as the screen grows,
    /// for example `case openDetail(id: String)`.
    enum Event {}
    
    // MARK: - Properties
    
    let screenId: ScreenId
    
    var eventSubject = PassthroughSubject<Event, Never>()
    var cancellables = Set<AnyCancellable>()
    
    /// Mirrors the saved setting so the view updates when it changes.
    private(set) var hasSeenWelcome: Bool
    
    // MARK: - Dependencies
    
    @ObservationIgnored
    @InjectableProperty private var store: AppDataStore
    
    @ObservationIgnored
    @InjectableProperty private var userDefaults: UserDefaultsServiceProtocol
    
    // MARK: - Init
    
    init(screenId: ScreenId) {
        self.screenId = screenId
        self.hasSeenWelcome = false
        self.hasSeenWelcome = userDefaults.bool(forKey: .hasSeenWelcome)
    }
    
    // MARK: - In-memory data (lost on quit)
    
    /// `AppDataStore` is `@Observable`, so the view updates when this changes.
    var counter: Int {
        store.counter
    }
    
    func increment() {
        store.counter += 1
    }
    
    func reset() {
        store.counter = 0
    }
    
    // MARK: - Saved setting (survives relaunch)
    
    func setHasSeenWelcome(_ value: Bool) {
        userDefaults.set(value, forKey: .hasSeenWelcome)
        hasSeenWelcome = value
        Logger.debug("hasSeenWelcome set to \(value)", privacy: .public)
    }
}
