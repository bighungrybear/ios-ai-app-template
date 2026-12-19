//
//  ScreenViewModel.swift
//  BasicTemplate
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation
import Combine

/// Protocol for screen identifier enums - must be String-backed
protocol ScreenIdentifiable: Hashable, RawRepresentable where Self.RawValue == String {}

/// Protocol for screen ViewModels that can be used in navigation paths
protocol ScreenViewModel {
    /// Associated type for events emitted by this ViewModel
    associatedtype EventType
    
    /// Screen identifier enum - must be a String-backed enum
    associatedtype ScreenId: ScreenIdentifiable
    
    /// Screen path identifier for navigation
    var screenId: ScreenId { get }
    
    /// Internal event subject for Combine-based event publishing
    var eventSubject: PassthroughSubject<EventType, Never> { get }
    
    /// Public publisher for coordinator to subscribe to events
    var eventPublisher: AnyPublisher<EventType, Never> { get }
    
    /// Storage for Combine subscriptions owned by this ViewModel
    @ObservationIgnored
    var cancellables: Set<AnyCancellable> { get set }
    
    func refresh()
}

extension ScreenViewModel {
    
    /// Default implementation of eventPublisher that erases eventSubject to AnyPublisher
    var eventPublisher: AnyPublisher<EventType, Never> {
        eventSubject.eraseToAnyPublisher()
    }
    
    func refresh() { }
}

