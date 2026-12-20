//
//  InjectableContainer.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation

/// Errors thrown when resolving dependencies from `InjectableContainer`
nonisolated public enum InjectionError: LocalizedError, Equatable {
    /// Nothing was stored for the requested type
    case notRegistered(type: String, registered: [String])
    
    public var errorDescription: String? {
        switch self {
        case .notRegistered(let type, let registered):
            let known = registered.isEmpty ? "none" : registered.joined(separator: ", ")
            return "No dependency registered for \(type). "
                + "Register it with InjectableContainer.current.store(...) in registerAll() before first use. "
                + "Registered types: \(known)."
        }
    }
}

/// How long a registered dependency lives.
public enum Lifetime {
    /// Created on first use, then the same instance every time.
    case lazySingleton
    /// A new instance on every resolve.
    case transient
}

/// The template's service locator.
///
/// - `store(_:)` registers an instance that is already built (a singleton).
/// - `register(_:lifetime:make:)` registers how to build one: once on first use, or every time.
/// - `makeScope()` makes a child container for a shorter-lived scope, such as one signed-in user.
/// - `withContainer(_:perform:)` swaps `current` for the length of a call, for previews and tests.
public class InjectableContainer {
    public static let shared = InjectableContainer()
    
    /// Active container instance used for dependency resolution
    public static var current = InjectableContainer.shared
    
    private enum Entry {
        case instance(Any)
        case lazy(() -> Any)
        case factory(() -> Any)
    }
    
    /// Thread-safe storage using NSLock
    private var registry = [String: Entry]()
    private let lock = NSLock()
    
    /// Where a lookup goes when this container has no entry.
    public let parent: InjectableContainer?
    
    public init(parent: InjectableContainer? = nil) {
        self.parent = parent
    }
    
    // MARK: Registration
    
    /// Stores a dependency instance in the registry (a singleton for this container)
    public func store<T>(_ item: T?) {
        guard let item else { return }
        set(.instance(item), for: T.self)
    }
    
    /// Registers how to build a dependency.
    ///
    /// ```swift
    /// register(ImageCache.self, lifetime: .lazySingleton) { ImageCache(limit: 200) }
    /// register(PriceFormatter.self, lifetime: .transient) { PriceFormatter() }
    /// ```
    /// `make` runs outside the container's lock, so it may resolve other dependencies.
    public func register<T>(_ type: T.Type = T.self, lifetime: Lifetime, make: @escaping () -> T) {
        switch lifetime {
        case .lazySingleton:
            set(.lazy(make), for: type)
        case .transient:
            set(.factory(make), for: type)
        }
    }
    
    /// Removes the registration for one type from this container (not from its parent).
    public func remove<T>(_ type: T.Type) {
        lock.lock()
        registry["\(type)"] = nil
        lock.unlock()
    }
    
    /// Whether this container or a parent can resolve the type.
    public func isRegistered<T>(_ type: T.Type) -> Bool {
        lock.lock()
        let local = registry["\(type)"] != nil
        lock.unlock()
        return local || (parent?.isRegistered(type) ?? false)
    }
    
    private func set<T>(_ entry: Entry, for type: T.Type) {
        lock.lock()
        registry["\(type)"] = entry
        lock.unlock()
    }
    
    // MARK: Resolution
    
    /// Retrieves a dependency instance by type
    /// Works for both concrete types and protocol types
    ///
    /// A missing registration is a programmer error: it is logged as a fault with the
    /// requested type, the call site and the registered types, asserts in debug builds,
    /// and stops with the same message in release builds. Use `resolveIfRegistered`
    /// or `resolveOrThrow` when a missing dependency is recoverable.
    public func resolve<T>(_ type: T.Type, file: StaticString = #fileID, line: UInt = #line) -> T {
        do {
            return try resolveOrThrow(type)
        } catch {
            let message = "\(error.localizedDescription) Requested at \(file):\(line)."
            Logger.log(message, category: .error, level: .fault, privacy: .public)
            assertionFailure(message, file: file, line: line)
            fatalError(message, file: file, line: line)
        }
    }
    
    /// Retrieves a dependency instance by type, throwing `InjectionError` when none is registered
    public func resolveOrThrow<T>(_ type: T.Type) throws(InjectionError) -> T {
        if let found: T = resolveLocally(type) {
            return found
        }
        if let parent, let found = try? parent.resolveOrThrow(type) {
            return found
        }
        throw InjectionError.notRegistered(type: "\(type)", registered: registeredKeys())
    }
    
    /// Retrieves a dependency instance by type, or nil when none is registered
    public func resolveIfRegistered<T>(_ type: T.Type) -> T? {
        try? resolveOrThrow(type)
    }
    
    private func resolveLocally<T>(_ type: T.Type) -> T? {
        let key = "\(type)"
        lock.lock()
        let entry = registry[key]
        lock.unlock()
        
        switch entry {
        case .instance(let value):
            return value as? T
        case .factory(let make):
            return make() as? T
        case .lazy(let make):
            // Build outside the lock so `make` can resolve other dependencies
            let built = make()
            lock.lock()
            defer { lock.unlock() }
            // Another caller may have built it first; keep the first instance
            if case .instance(let existing)? = registry[key] {
                return existing as? T
            }
            registry[key] = .instance(built)
            return built as? T
        case nil:
            return nil
        }
    }
    
    private func registeredKeys() -> [String] {
        lock.lock()
        let local = Set(registry.keys)
        lock.unlock()
        return local.union(parent?.registeredKeys() ?? []).sorted()
    }
    
    // MARK: Scopes
    
    /// A child container: its own registrations win, everything else comes from this one.
    /// Drop the child to drop everything registered in it (for example on sign-out).
    public func makeScope() -> InjectableContainer {
        InjectableContainer(parent: self)
    }
    
    // MARK: Swapping the current container
    
    /// Run `body` with `container` as `current`, then put the previous one back.
    ///
    /// Tests that use it must not run in parallel with other tests that read `current`
    /// (mark the suite `.serialized`). Prefer passing dependencies to the initializer where you can.
    @discardableResult
    public static func withContainer<R>(_ container: InjectableContainer, perform body: () throws -> R) rethrows -> R {
        let previous = current
        current = container
        defer { current = previous }
        return try body()
    }
    
    /// Async variant of `withContainer(_:perform:)`.
    @discardableResult
    public static func withContainer<R>(_ container: InjectableContainer, perform body: () async throws -> R) async rethrows -> R {
        let previous = current
        current = container
        defer { current = previous }
        return try await body()
    }
    
    /// Clears all registered dependencies (useful for testing)
    public func reset() {
        lock.lock()
        registry.removeAll()
        lock.unlock()
    }
}
