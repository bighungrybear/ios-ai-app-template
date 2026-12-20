//
//  CoordinatorEnvironment.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

/// Environment key for accessing coordinator from child views
private struct CoordinatorEnvironmentKey: EnvironmentKey {
    static let defaultValue: (any CoordinatorProtocol)? = nil
}

extension EnvironmentValues {
    /// Access the coordinator from any view in the hierarchy
    var coordinator: (any CoordinatorProtocol)? {
        get { self[CoordinatorEnvironmentKey.self] }
        set { self[CoordinatorEnvironmentKey.self] = newValue }
    }
}

