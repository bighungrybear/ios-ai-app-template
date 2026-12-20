//
//  StorageTests.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// Saving to files and reading back, in a temporary folder

import Foundation
import Testing
@testable import BJJDrillSergeant

@MainActor
final class StorageTests {
    
    private let directory = URL.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
    
    deinit {
        try? FileManager.default.removeItem(at: directory)
    }
    
    /// A store that reads the files again, as after a relaunch
    private func openStore(clock: FakeClock? = nil) -> AppDataStore {
        makeStore(storage: FileStorageService(directory: directory), clock: clock)
    }
    
    /// Saves one of everything
    private func fill(_ store: AppDataStore) throws {
        store.addRoutine(name: "Mine", exerciseIDs: [7, 2])
        store.addRoutine(name: "Other", exerciseIDs: [18])
        store.logFinished(try builtIn("mat-basics"))
        store.logFinished(.routine(try #require(store.routines.first)))
        store.toggleFavorite(.exercise(14))
        store.toggleFavorite(.workout("fight-pace"))
        store.saveProfile(Profile(name: "Chan", weightKg: 80.3))
    }
    
    @Test func everythingIsThereAfterARelaunch() throws {
        // A date with fractions of a second must come back exactly
        let clock = FakeClock(now: Date(timeIntervalSinceReferenceDate: 795_268_800.123456789))
        let store = openStore(clock: clock)
        try fill(store)
        
        let reopened = openStore()
        #expect(reopened.routines == store.routines)
        #expect(reopened.routines.map(\.name) == ["Other", "Mine"])
        #expect(reopened.log == store.log)
        #expect(reopened.log.map(\.name) == ["Other", "Mat Basics"])
        #expect(reopened.log.first?.finishedAt == clock.now)
        #expect(reopened.favorites == [.workout("fight-pace"), .exercise(14)])
        #expect(reopened.profile == Profile(name: "Chan", weightKg: 80.3))
    }
    
    @Test func removalsAreSavedToo() throws {
        let store = openStore()
        try fill(store)
        store.deleteRoutine(id: try #require(store.routines.first).id)
        store.toggleFavorite(.exercise(14))
        store.saveProfile(Profile())
        
        let reopened = openStore()
        #expect(reopened.routines.map(\.name) == ["Mine"])
        #expect(reopened.favorites == [.workout("fight-pace")])
        #expect(reopened.profile == Profile())
    }
    
    @Test func missingFilesAreEmpty() {
        let store = openStore()
        #expect(store.routines.isEmpty)
        #expect(store.log.isEmpty)
        #expect(store.favorites.isEmpty)
        #expect(store.profile == Profile())
    }
    
    @Test(arguments: [StorageFile.routines, .log, .favorites, .profile])
    func anUnreadableFileIsEmptyAndTheOthersStillLoad(file: StorageFile) throws {
        try fill(openStore())
        try Data("not json".utf8).write(to: directory.appending(path: "\(file.rawValue).json"))
        
        let store = openStore()
        #expect(store.routines.count == (file == .routines ? 0 : 2))
        #expect(store.log.count == (file == .log ? 0 : 2))
        #expect(store.favorites.count == (file == .favorites ? 0 : 2))
        #expect(store.profile.name == (file == .profile ? "" : "Chan"))
    }
    
    @Test func savingWorksAgainAfterAnUnreadableFile() throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data("not json".utf8).write(to: directory.appending(path: "routines.json"))
        openStore().addRoutine(name: "New", exerciseIDs: [1])
        #expect(openStore().routines.map(\.name) == ["New"])
    }
    
    @Test func aFailedSaveKeepsTheDataWhileTheAppRuns() throws {
        // A file where the folder should be
        try Data().write(to: directory)
        let store = openStore()
        store.addRoutine(name: "Unsaved", exerciseIDs: [1])
        #expect(store.routines.map(\.name) == ["Unsaved"])
        #expect(openStore().routines.isEmpty)
    }
}
