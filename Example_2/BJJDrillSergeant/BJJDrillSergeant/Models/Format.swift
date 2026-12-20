//
//  Format.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation

nonisolated enum Format {
    
    static func minutes(_ minutes: Int) -> String {
        "\(minutes) min"
    }
    
    static func calories(_ calories: Int) -> String {
        "\(calories) kcal"
    }
}
