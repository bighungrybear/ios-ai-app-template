//
//  AppModel.swift
//  BasicTemplate
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation
import Combine

/// App lifecycle transitions, published by `AppModel.lifecyclePublisher`
enum AppLifecycleEvent: Equatable {
    case didBecomeActive
    case willResignActive
    case didEnterBackground
}

/// App lifecycle state - registered in InjectableContainer.
/// Data that screens share goes in `AppDataStore`.
@Observable
final class AppModel {
    
    nonisolated(unsafe) static let shared = AppModel()
    
    // MARK: - Properties
    
    /// Whether the app is currently in the foreground and active
    private(set) var isActive = false
    
    @ObservationIgnored
    private let lifecycleSubject = PassthroughSubject<AppLifecycleEvent, Never>()
    
    /// Typed publisher for app lifecycle transitions.
    /// Subscribe from ViewModels or services instead of using NotificationCenter.
    var lifecyclePublisher: AnyPublisher<AppLifecycleEvent, Never> {
        lifecycleSubject.eraseToAnyPublisher()
    }
    
    // MARK: - Initialization
    
    init() {}
    
    // MARK: - Methods
    
    /// Records a lifecycle transition and publishes it. Called by MainApp on scenePhase changes.
    func send(_ event: AppLifecycleEvent) {
        isActive = event == .didBecomeActive
        lifecycleSubject.send(event)
    }
}
