//
//  Favorite.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: MIT
//

import Foundation

nonisolated enum Favorite: Hashable, Codable {
    case workout(String)
    case exercise(Int)
}
