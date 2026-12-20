//
//  ScreenIdViewModel.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation
import Combine

/// This is the viewModel you should use if the View does not require to access information inside the view Model
struct ScreenIdViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
    /// Screen identifier enum value - REQUIRED by ScreenViewModel protocol
    let screenId: ScreenId
    
    /// Event type - empty enum for ViewModels that don't emit events
    enum EventType {}
    
    /// Event subject - PassthroughSubject for events
    var eventSubject = PassthroughSubject<EventType, Never>()
    
    /// Cancellables storage
    var cancellables = Set<AnyCancellable>()
}
