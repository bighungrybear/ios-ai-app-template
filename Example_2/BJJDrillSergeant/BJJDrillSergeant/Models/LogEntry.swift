//
//  LogEntry.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation

/// A finished workout. It keeps its own copy of the values, so it never changes later.
nonisolated struct LogEntry: Identifiable, Hashable, Codable {
    let id: UUID
    let name: String
    let minutes: Int
    let calories: Int
    let finishedAt: Date
}
