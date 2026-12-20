//
//  TabCoordinator.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation
import Observation

/// The app's tabs, in the order of the tab bar.
nonisolated enum AppTab: String, CaseIterable {
    case home
    case workouts
    case routines
    case log
    
    var title: String { rawValue.capitalized }
    
    var systemImage: String {
        switch self {
        case .home: "house.fill"
        case .workouts: "dumbbell.fill"
        case .routines: "list.star"
        case .log: "calendar"
        }
    }
}

/// Owns the selected tab and one `AppCoordinator` per tab.
///
/// All of them live as long as the app, so every tab keeps its stack and the state of its screens.
@Observable
final class TabCoordinator {
    
    var selected: AppTab = .home
    
    @ObservationIgnored private let coordinators: [AppTab: AppCoordinator]
    
    init() {
        coordinators = Dictionary(uniqueKeysWithValues: AppTab.allCases.map { tab in
            (tab, AppCoordinator(root: tab.rootScreen))
        })
        for coordinator in coordinators.values {
            coordinator.onSelectTab = { [weak self] tab in
                self?.selected = tab
            }
        }
    }
    
    func coordinator(for tab: AppTab) -> AppCoordinator {
        // init makes one for every tab
        coordinators[tab]!
    }
}

private extension AppTab {
    var rootScreen: AppCoordinator.ScreenId {
        switch self {
        case .home: .home
        case .workouts: .workouts
        case .routines: .routines
        case .log: .log
        }
    }
}
