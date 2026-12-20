//
//  Layout.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import CoreGraphics

/// Spacing shared by all screens. SwiftUI has a protocol with this name: write `SwiftUI.Layout` for that one.
nonisolated enum Layout {
    static let sideMargin: CGFloat = 35
    static let cardSpacing: CGFloat = 16
    static let cardRadius: CGFloat = 20
    static let pillRadius: CGFloat = 32
    static let tapSize: CGFloat = 44
}
