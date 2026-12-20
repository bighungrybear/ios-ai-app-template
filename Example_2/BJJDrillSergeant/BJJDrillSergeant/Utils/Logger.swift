//
//  Logger.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation
import os.log

/// Unified logging utility using OSLog with categories for different log types
///
/// Nonisolated so code off the main actor (actors, background tasks) can log too.
nonisolated enum Logger {
    
    // MARK: - Constants
    
    /// Subsystem identifier for the app
    private static let subsystem = Bundle.main.bundleIdentifier ?? "com.example.bjjdrillsergeant"
    
    /// Log categories for different types of logging
    enum Category: String {
        case error = "Error"
        case navigation = "Navigation"
        case general = "General"
    }
    
    /// Privacy of the logged content.
    ///
    /// Private content is redacted in logs collected without a debugger attached.
    /// Anything that may contain user data must stay `.private` (the default);
    /// use `.public` only for static text and non-user values such as screen IDs or counts.
    enum Privacy {
        case `public`
        case `private`
    }
    
    /// Log levels
    enum Level {
        case debug
        case info
        case error
        case fault
    }
    
    // MARK: - Private Methods
    
    /// Get OSLog instance for a specific category
    private static func log(for category: Category) -> OSLog {
        return OSLog(subsystem: subsystem, category: category.rawValue)
    }
    
    /// Convert Logger.Level to OSLogType
    private static func osLogType(for level: Level) -> OSLogType {
        switch level {
        case .debug:
            return .debug
        case .info:
            return .info
        case .error:
            return .error
        case .fault:
            return .fault
        }
    }
    
    // MARK: - Public Methods
    
    /// Log a message with specified category and level
    /// - Parameters:
    ///   - message: The message to log
    ///   - category: The log category (default: .general)
    ///   - level: The log level (default: .debug)
    ///   - privacy: Privacy of the message (default: .private)
    static func log(_ message: String, category: Category = .general, level: Level = .debug, privacy: Privacy = .private) {
        let osLog = log(for: category)
        let osLogType = osLogType(for: level)
        switch privacy {
        case .public:
            os_log("%{public}@", log: osLog, type: osLogType, message)
        case .private:
            os_log("%{private}@", log: osLog, type: osLogType, message)
        }
    }
    
    /// Log general error
    /// - Parameters:
    ///   - error: The error to log
    ///   - privacy: Privacy of the error description (default: .private)
    static func logError(_ error: Error, privacy: Privacy = .private) {
        let logMessage = "❌ Error: \(error.localizedDescription)"
        log(logMessage, category: .error, level: .error, privacy: privacy)
    }
    
    /// Log info message
    /// - Parameters:
    ///   - message: The message to log
    ///   - privacy: Privacy of the message (default: .private)
    static func info(_ message: String, privacy: Privacy = .private) {
        log(message, category: .general, level: .info, privacy: privacy)
    }
    
    /// Log debug message
    /// - Parameters:
    ///   - message: The message to log
    ///   - privacy: Privacy of the message (default: .private)
    static func debug(_ message: String, privacy: Privacy = .private) {
        log(message, category: .general, level: .debug, privacy: privacy)
    }
}
