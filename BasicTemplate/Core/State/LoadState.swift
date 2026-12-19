//
//  LoadState.swift
//  BasicTemplate
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// The state of something a screen loads.

import Foundation

/// The state of something a screen loads. View models expose one `LoadState` per resource
/// and views switch over it.
///
/// ```swift
/// @Observable
/// final class ProfileViewModel<ScreenId: ScreenIdentifiable>: ScreenViewModel {
///     private(set) var profile: LoadState<Profile> = .idle
///
///     func load() async {
///         profile = .loading
///         profile = await LoadState.capture { try await profileService.load() }
///     }
/// }
/// ```
nonisolated enum LoadState<Value: Sendable>: Sendable {
    /// Nothing requested yet.
    case idle
    /// A request is running and there is nothing to show.
    case loading
    case loaded(Value)
    case failed(AppError)
    
    /// The loaded value, if any.
    var value: Value? {
        if case .loaded(let value) = self { return value }
        return nil
    }
    
    /// The failure, if any.
    var error: AppError? {
        if case .failed(let error) = self { return error }
        return nil
    }
    
    var isLoading: Bool {
        if case .loading = self { return true }
        return false
    }
    
    /// Run `operation` and wrap its result or error.
    static func capture(_ operation: () async throws -> Value) async -> LoadState {
        do {
            return .loaded(try await operation())
        } catch {
            return .failed(AppError.map(error))
        }
    }
}

nonisolated extension LoadState: Equatable where Value: Equatable {}
