//
//  StorageService.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// Saves the user's data on the device.

import Foundation

nonisolated enum StorageFile: String {
    case routines
    case log
    case favorites
    case profile
}

protocol StorageServiceProtocol {
    /// Nil if nothing is saved or it cannot be read.
    func load<T: Decodable>(_ type: T.Type, from file: StorageFile) -> T?
    func save<T: Encodable>(_ value: T, to file: StorageFile)
}

/// One JSON file per `StorageFile`. Problems are logged, never shown.
final class FileStorageService: StorageServiceProtocol {
    
    private let directory: URL
    
    init(directory: URL) {
        self.directory = directory
    }
    
    func load<T: Decodable>(_ type: T.Type, from file: StorageFile) -> T? {
        do {
            return try JSONDecoder().decode(type, from: Data(contentsOf: url(for: file)))
        } catch CocoaError.fileReadNoSuchFile {
            return nil
        } catch {
            Logger.log("Cannot read \(file.rawValue): \(error)", category: .error, level: .error)
            return nil
        }
    }
    
    func save<T: Encodable>(_ value: T, to file: StorageFile) {
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try JSONEncoder().encode(value).write(to: url(for: file), options: .atomic)
        } catch {
            Logger.log("Cannot save \(file.rawValue): \(error)", category: .error, level: .error)
        }
    }
    
    private func url(for file: StorageFile) -> URL {
        directory.appending(path: "\(file.rawValue).json")
    }
}

/// Keeps the data in memory only, for previews and tests.
final class InMemoryStorageService: StorageServiceProtocol {
    
    private var values: [StorageFile: Any] = [:]
    
    func load<T: Decodable>(_ type: T.Type, from file: StorageFile) -> T? {
        values[file] as? T
    }
    
    func save<T: Encodable>(_ value: T, to file: StorageFile) {
        values[file] = value
    }
}
