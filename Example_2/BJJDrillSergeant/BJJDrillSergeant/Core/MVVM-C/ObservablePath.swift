//
//  ObservablePath.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

/// Observable wrapper for navigation path array to enable SwiftUI observation
/// Behaves like a collection where appending ScreenViewModels automatically updates pathStack
@Observable
class ObservablePath<ScreenId: ScreenIdentifiable> {
    
    // MARK: Type
    
    /// Identifiable wrapper for Screen presentation by sheet or full cover
    struct PresentationIdentifier: Identifiable {
        let id: String
    }
    
    // MARK: Properties
    
    @ObservationIgnored
    private(set) var viewModelStack: [any ScreenViewModel]
    
    /// The array of screen path strings, automatically synced with value
    var pathIdStack: [String] = [] {
        didSet {
            // Log screen transitions (screen IDs are not user data, so they are public)
            let oldStack = oldValue
            let newStack = pathIdStack
            
            if oldStack.count < newStack.count {
                // Screen added (navigation forward)
                let added = newStack.suffix(newStack.count - oldStack.count)
                Logger.log("➡️ NAVIGATE TO: \(added.joined(separator: ", "))", category: .navigation, privacy: .public)
                Logger.log("📊 Path stack: \(newStack)", category: .navigation, privacy: .public)
            } else if oldStack.count > newStack.count {
                // Screen removed (navigation back)
                let removed = oldStack.suffix(oldStack.count - newStack.count)
                Logger.log("⬅️ NAVIGATE BACK FROM: \(removed.joined(separator: ", "))", category: .navigation, privacy: .public)
                Logger.log("📊 Path stack: \(newStack)", category: .navigation, privacy: .public)
            } else if oldStack != newStack {
                // Stack replaced (same count but different content)
                Logger.log("🔄 REPLACED: \(oldStack) → \(newStack)", category: .navigation, privacy: .public)
                Logger.log("📊 Path stack: \(newStack)", category: .navigation, privacy: .public)
            }
            
            // Sync value array when pathIdStack changes externally (e.g., from NavigationStack back button)
            if pathIdStack.count < viewModelStack.count {
                // Entries were removed - sync value array
                let countToRemove = viewModelStack.count - pathIdStack.count
                for _ in 0..<countToRemove {
                    viewModelStack.removeLast()
                }
            } else if pathIdStack.count > viewModelStack.count {
                // Entries are only added through this class, so this should not happen
                Logger.log("Path grew outside ObservablePath", category: .navigation, level: .error, privacy: .public)
            }
        }
    }
    
    var currentPathId: ScreenId? {
        guard let lastPath = pathIdStack.last else { return nil }
        return Self.screenId(fromEntry: lastPath)
    }
    
    // MARK: Path entries
    
    /// The string `NavigationStack` sees for the screen at `index`: `"<screenId>#<index>"`.
    ///
    /// The position makes every entry unique, so the same screen can be on the stack twice
    /// (a detail screen opened from another detail screen) and each entry still finds its own
    /// view model.
    static func pathEntry(for screenId: ScreenId, at index: Int) -> String {
        "\(screenId.rawValue)#\(index)"
    }
    
    /// The screen of a path entry made by `pathEntry(for:at:)`.
    static func screenId(fromEntry entry: String) -> ScreenId? {
        let rawValue = entry.split(separator: "#", maxSplits: 1).first.map(String.init) ?? entry
        return ScreenId(rawValue: rawValue)
    }
    
    /// The stack position of a path entry made by `pathEntry(for:at:)`.
    static func index(fromEntry entry: String) -> Int? {
        guard let marker = entry.lastIndex(of: "#") else { return nil }
        return Int(entry[entry.index(after: marker)...])
    }
    
    /// The view model a path entry stands for, if it is still on the stack.
    func viewModel(forEntry entry: String) -> (any ScreenViewModel)? {
        guard let index = Self.index(fromEntry: entry),
              index < viewModelStack.count,
              pathIdStack.indices.contains(index),
              pathIdStack[index] == entry
        else { return nil }
        return viewModelStack[index]
    }
    
    /// Rebuild every entry after a change in the middle of the stack.
    private func renumberEntries() {
        pathIdStack = viewModelStack.enumerated().map { index, viewModel in
            Self.entry(for: viewModel, at: index)
        }
    }
    
    private static func entry(for viewModel: any ScreenViewModel, at index: Int) -> String {
        "\(viewModel.screenId.rawValue)#\(index)"
    }
    
    var _rootViewModel: (any ScreenViewModel)?
    
    @ObservationIgnored
    var rootViewModelCreate: (()->(any ScreenViewModel)?)?
    
    @ObservationIgnored
    var rootViewModel: (any ScreenViewModel)? {
        get {
            if _rootViewModel == nil {
                _rootViewModel = rootViewModelCreate?()
            }
            
            return _rootViewModel
        }
        
        set {
            _rootViewModel = newValue
        }
    }
    
    var sheet: PresentationIdentifier? {
        didSet {
            // SwiftUI sets sheet to nil when the user swipes the sheet away.
            // Release its view model too, so the screen (or a child coordinator's flow) does not stay in memory
            if sheet == nil, sheetViewModel != nil {
                sheetViewModel = nil
            }
        }
    }
    var sheetViewModel: (any ScreenViewModel)? {
        didSet {
            sheet = if let screenId = sheetViewModel?.screenId {
                PresentationIdentifier(id: screenId.rawValue)
            } else {
                nil
            }
        }
    }
    
    var fullCover: PresentationIdentifier? {
        didSet {
            // SwiftUI sets fullCover to nil when a view inside it calls @Environment(\.dismiss).
            // Release its view model too, so the screen (or a child coordinator's flow) does not stay in memory
            if fullCover == nil, fullCoverViewModel != nil {
                fullCoverViewModel = nil
            }
        }
    }
    var fullCoverViewModel: (any ScreenViewModel)? {
        didSet {
            fullCover = if let screenId = fullCoverViewModel?.screenId {
                PresentationIdentifier(id: screenId.rawValue)
            } else {
                nil
            }
        }
    }
    
    init(_ path: [any ScreenViewModel] = []) {
        // Build pathStack incrementally by appending each item
        self.viewModelStack = path
        self.pathIdStack = path.enumerated().map { index, viewModel in
            Self.entry(for: viewModel, at: index)
        }
    }
}

// MARK: - Collection-like Methods
extension ObservablePath {
    /// Append a ScreenViewModel to the path, automatically updating pathStack
    func append(_ viewModel: any ScreenViewModel) {
        viewModelStack.append(viewModel)
        pathIdStack.append(Self.entry(for: viewModel, at: viewModelStack.count - 1))
    }
    
    /// Remove the last ScreenViewModel from the path, automatically updating pathStack
    @discardableResult
    func removeLast() -> (any ScreenViewModel)? {
        guard !viewModelStack.isEmpty else { return nil }
        let removed = viewModelStack.removeLast()
        pathIdStack.removeLast()
        return removed
    }
    
    /// Replace the last ScreenViewModel in the path with a new one, automatically updating pathStack
    /// - Parameter viewModel: The new ScreenViewModel to replace the last one
    /// - Returns: `true` if the replacement was successful, `false` if the path was empty
    @discardableResult
    func replaceLast(_ viewModel: any ScreenViewModel) -> Bool {
        guard !viewModelStack.isEmpty else { return false }
        viewModelStack[viewModelStack.count - 1] = viewModel
        pathIdStack[pathIdStack.count - 1] = Self.entry(for: viewModel, at: viewModelStack.count - 1)
        return true
    }
    
    /// Remove all ScreenViewModels from the path, automatically updating pathStack
    func removeAll(keepingCapacity: Bool = false) {
        viewModelStack.removeAll(keepingCapacity: keepingCapacity)
        pathIdStack.removeAll(keepingCapacity: keepingCapacity)
    }
    
    /// Remove ScreenViewModels at the specified indices, automatically updating pathStack
    func remove(atOffsets offsets: IndexSet) {
        // Remove in reverse order to maintain correct indices
        for index in offsets.sorted(by: >) {
            viewModelStack.remove(at: index)
        }
        renumberEntries()
    }
    
    /// Insert a ScreenViewModel at the specified index, automatically updating pathStack
    func insert(_ viewModel: any ScreenViewModel, at index: Int) {
        viewModelStack.insert(viewModel, at: index)
        renumberEntries()
    }
    
    /// Remove a ScreenViewModel at the specified index, automatically updating pathStack
    @discardableResult
    func remove(at index: Int) -> any ScreenViewModel {
        let removed = viewModelStack.remove(at: index)
        renumberEntries()
        return removed
    }
    
    func removeLast(to screenId: ScreenId) {
        var count = 0
        for vm in viewModelStack.reversed() {
            if (vm.screenId as? ScreenId) == screenId {
                break
            }
            
            count += 1
            viewModelStack.removeLast()
            continue
        }
        
        pathIdStack.removeLast(count)
    }
    
    /// Remove a ScreenViewModel from the path, automatically updating pathStack
    /// - Parameter viewModel: The ScreenViewModel to remove
    /// - Returns: The removed ScreenViewModel if found, `nil` otherwise
    @discardableResult
    func remove(_ viewModel: any ScreenViewModel) -> (any ScreenViewModel)? {
        guard let index = viewModelStack.firstIndex(where: { 
            ($0 as AnyObject) === (viewModel as AnyObject)
        }) else {
            return nil
        }
        
        return remove(at: index)
    }
}
