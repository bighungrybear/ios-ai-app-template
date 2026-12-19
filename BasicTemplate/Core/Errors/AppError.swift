//
//  AppError.swift
//  BasicTemplate
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// The one error type screens see.

import Foundation

/// Every failure becomes one of these before a view model sees it, so screens handle a short,
/// known list instead of `URLError`, `DecodingError` and friends. Convert with `AppError.map(_:)`.
nonisolated enum AppError: Error, Equatable, LocalizedError {
    case offline
    case timeout
    case server(statusCode: Int, message: String?)
    case decoding(String)
    /// Bad input. The message is shown to the user, so write it for them.
    case validation(String)
    case cancelled
    case unknown(String)
    
    /// Text for an alert or error message.
    var errorDescription: String? {
        switch self {
        case .offline: "You're offline. Check your connection and try again."
        case .timeout: "This is taking too long. Try again."
        case .server: "Something went wrong on our side. Please try again."
        case .decoding: "The app couldn't read the response. It may need an update."
        case .validation(let message): message
        case .cancelled: "Cancelled."
        case .unknown(let message): message.isEmpty ? "Something went wrong." : message
        }
    }
    
    /// Convert any error into an `AppError`.
    static func map(_ error: Error) -> AppError {
        switch error {
        case let appError as AppError:
            return appError
        case let urlError as URLError:
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .cannotFindHost, .cannotConnectToHost:
                return .offline
            case .timedOut:
                return .timeout
            case .cancelled:
                return .cancelled
            default:
                return .unknown(urlError.localizedDescription)
            }
        case is DecodingError:
            return .decoding(String(describing: error))
        case is CancellationError:
            return .cancelled
        default:
            return .unknown(error.localizedDescription)
        }
    }
}
