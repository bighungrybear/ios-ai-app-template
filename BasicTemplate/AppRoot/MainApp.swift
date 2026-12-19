//
//  MainApp.swift
//  BasicTemplate
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

@main
struct MainApp: App {
    
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    /// Owns the navigation stack. Same instance that `registerAll()` stores in the container.
    private let coordinator: AppCoordinator
    
    /// Shared app model - injected via InjectableContainer
    @InjectableProperty private var appModel: AppModel
    
    init() {
        // Register all dependencies at app startup
        InjectableContainer.current.registerAll()
        coordinator = InjectableContainer.current.resolve(AppCoordinator.self)
    }
    
    @Environment(\.scenePhase) private var scenePhase
    
    var body: some Scene {
        WindowGroup {
            CoordinatorView(coordinator: coordinator)
                .onChange(of: scenePhase) { _, newPhase in
                    // Publish typed lifecycle events - subscribe via appModel.lifecyclePublisher
                    switch newPhase {
                    case .active:
                        appModel.send(.didBecomeActive)
                    case .inactive:
                        appModel.send(.willResignActive)
                    case .background:
                        appModel.send(.didEnterBackground)
                    @unknown default:
                        break
                    }
                }
        }
    }
}
