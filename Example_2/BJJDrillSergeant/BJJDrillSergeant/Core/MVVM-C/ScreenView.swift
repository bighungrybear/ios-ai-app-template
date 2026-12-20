//
//  ScreenView.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

/// Protocol for screen views that can be created from a ScreenViewModel
/// All screen views should conform to this protocol to enable type-safe view creation
protocol ScreenView: View {
    /// The specific ViewModel type this screen view requires
    associatedtype ViewModelType: ScreenViewModel
    
    /// Required initializer that takes the ViewModelType
    init(viewModel: ViewModelType)
}

// Default implementation using protocol extension
extension ScreenView {
    /// Creates the screen view from a protocol-typed ScreenViewModel
    /// Returns the view if the ViewModel matches the expected type, EmptyView otherwise
    /// - Parameter viewModel: An optional protocol-typed ScreenViewModel
    /// - Returns: The screen view if conversion succeeds, EmptyView otherwise
    @ViewBuilder
    static func from(viewModel: (any ScreenViewModel)?) -> some View {
        if let viewModel = viewModel,
           let typedViewModel = viewModel as? ViewModelType {
            Self(viewModel: typedViewModel)
        } else {
            EmptyView()
        }
    }
}

