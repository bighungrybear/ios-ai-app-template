//
//  HomeViewModel.swift
//  BasicTemplate
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// The root screen: an empty starting point.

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
    
    // Get services and shared data here, for example:
    // @ObservationIgnored
    // @InjectableProperty private var store: AppDataStore
    
    // MARK: - Init
    
    init(screenId: ScreenId) {
        self.screenId = screenId
    }
}
