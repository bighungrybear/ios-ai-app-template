//
//  InjectableProperty.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation

/// Property wrapper that resolves dependencies from the current container
@propertyWrapper
public struct InjectableProperty<T> {
    /// Declaration site of the property, reported when the dependency is missing
    private let file: StaticString
    private let line: UInt
    
    public var wrappedValue: T {
        InjectableContainer.current.resolve(T.self, file: file, line: line)
    }
    
    public init(file: StaticString = #fileID, line: UInt = #line) {
        self.file = file
        self.line = line
    }
}
