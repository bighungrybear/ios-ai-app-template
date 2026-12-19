//
//  AppDataStore.swift
//  BasicTemplate
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// Data shared between screens while the app runs.

import Foundation
import Observation

/// Data that several screens read and change while the app is running. It lives in memory
/// only and is lost when the app quits; save anything that must survive in `UserDefaultsService`.
///
/// Registered in `registerAll()`; get it with `@InjectableProperty private var store: AppDataStore`.
/// `@Observable`, so views update when a value changes.
///
/// `AppModel` is for app lifecycle events; this is for the app's own data.
@Observable
final class AppDataStore {
    
    /// Example value. Replace with your app's shared data.
    var counter = 0
    
    init() {}
}
