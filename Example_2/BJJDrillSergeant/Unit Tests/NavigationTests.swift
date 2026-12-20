//
//  NavigationTests.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// View models send their events; the tests look at the stacks of the tabs.

import Combine
import Foundation
import Testing
@testable import BJJDrillSergeant

@MainActor
struct NavigationTests {
    
    private typealias Screen = AppCoordinator.ScreenId
    private typealias Flow = RoutineFlowCoordinator<Screen>
    
    private let tabs = TabCoordinator()
    private let bridge = Catalog.exercises[1]
    private let sprawl = Catalog.exercises[10]
    
    // MARK: - Helpers
    
    private func stack(_ tab: AppTab) -> [Screen] {
        stack(of: tabs.coordinator(for: tab))
    }
    
    private func stack(of coordinator: AppCoordinator) -> [Screen] {
        coordinator.observablePath.viewModelStack.compactMap { $0.screenId as? Screen }
    }
    
    /// The view model of a tab's first screen
    private func first<T>(_ tab: AppTab, as type: T.Type = T.self) throws -> T {
        try #require(tabs.coordinator(for: tab).observablePath.rootViewModel as? T)
    }
    
    /// The view model of the screen a tab shows on top
    private func top<T>(_ tab: AppTab, as type: T.Type = T.self) throws -> T {
        try #require(tabs.coordinator(for: tab).observablePath.viewModelStack.last as? T)
    }
    
    private func openFlow() throws -> Flow {
        try first(.routines, as: RoutinesViewModel<Screen>.self).createRoutine()
        return try #require(tabs.coordinator(for: .routines).observablePath.fullCoverViewModel as? Flow)
    }
    
    private func firstStep(of flow: Flow) throws -> PickExercisesViewModel<Flow.ScreenId> {
        try #require(flow.observablePath.rootViewModel as? PickExercisesViewModel)
    }
    
    private func secondStep(of flow: Flow) throws -> NameRoutineViewModel<Flow.ScreenId> {
        try #require(flow.observablePath.viewModelStack.last as? NameRoutineViewModel)
    }
    
    // MARK: - Tabs
    
    @Test func theAppOpensOnHomeWithFourTabsInOrder() {
        #expect(tabs.selected == .home)
        #expect(AppTab.allCases.map(\.title) == ["Home", "Workouts", "Routines", "Log"])
    }
    
    @Test func everyTabStartsWithItsOwnScreen() throws {
        _ = try first(.home, as: HomeViewModel<Screen>.self)
        _ = try first(.workouts, as: WorkoutsViewModel<Screen>.self)
        _ = try first(.routines, as: RoutinesViewModel<Screen>.self)
        _ = try first(.log, as: LogViewModel<Screen>.self)
        for tab in AppTab.allCases {
            #expect(tabs.coordinator(for: tab).root.rawValue == tab.rawValue)
            #expect(stack(tab).isEmpty)
        }
    }
    
    @Test func everyTabKeepsItsOwnStackAndScreens() throws {
        try first(.home, as: HomeViewModel<Screen>.self).openSearch()
        try first(.workouts, as: WorkoutsViewModel<Screen>.self).openWorkout(builtIn("mat-basics"))
        let search = try top(.home, as: SearchViewModel<Screen>.self)
        
        tabs.selected = .workouts
        try top(.workouts, as: WorkoutViewModel<Screen>.self).openExercise(bridge)
        tabs.selected = .home
        
        #expect(stack(.home) == [.search])
        #expect(stack(.workouts) == [.workout, .exercise])
        #expect(stack(.routines).isEmpty)
        #expect(stack(.log).isEmpty)
        #expect(try top(.home, as: SearchViewModel<Screen>.self) === search)
    }
    
    @Test func theBannerSwitchesToWorkoutsAsTheUserLeftIt() throws {
        try first(.workouts, as: WorkoutsViewModel<Screen>.self).openWorkout(builtIn("mat-basics"))
        
        try first(.home, as: HomeViewModel<Screen>.self).openWorkoutsTab()
        
        #expect(tabs.selected == .workouts)
        #expect(stack(.workouts) == [.workout])
        #expect(stack(.home).isEmpty)
    }
    
    @Test func everyFirstScreenOpensSearchAndProfileInItsTab() throws {
        try first(.home, as: HomeViewModel<Screen>.self).openSearch()
        try first(.workouts, as: WorkoutsViewModel<Screen>.self).openSearch()
        try first(.routines, as: RoutinesViewModel<Screen>.self).openSearch()
        try first(.log, as: LogViewModel<Screen>.self).openSearch()
        for tab in AppTab.allCases {
            #expect(stack(tab) == [.search])
            tabs.coordinator(for: tab).navigateToRoot()
        }
        
        try first(.home, as: HomeViewModel<Screen>.self).openProfile()
        try first(.workouts, as: WorkoutsViewModel<Screen>.self).openProfile()
        try first(.routines, as: RoutinesViewModel<Screen>.self).openProfile()
        try first(.log, as: LogViewModel<Screen>.self).openProfile()
        for tab in AppTab.allCases {
            #expect(stack(tab) == [.profile])
        }
    }
    
    // MARK: - Screens
    
    @Test func everyScreenIdBuildsItsViewModel() {
        InjectableContainer.withContainer(.makePreview()) {
            let coordinator = AppCoordinator()
            #expect(coordinator.createViewModel(for: .home) is HomeViewModel<Screen>)
            #expect(coordinator.createViewModel(for: .workouts) is WorkoutsViewModel<Screen>)
            #expect(coordinator.createViewModel(for: .routines) is RoutinesViewModel<Screen>)
            #expect(coordinator.createViewModel(for: .log) is LogViewModel<Screen>)
            #expect(coordinator.createViewModel(for: .search) is SearchViewModel<Screen>)
            #expect(coordinator.createViewModel(for: .favorites) is FavoritesViewModel<Screen>)
            #expect(coordinator.createViewModel(for: .profile) is ProfileViewModel<Screen>)
            #expect(coordinator.createViewModel(for: .editProfile) is EditProfileViewModel<Screen>)
            #expect(coordinator.createViewModel(for: .createRoutine) is Flow)
            // These two need an item and have their own routes, tested below
            #expect(coordinator.createViewModel(for: .workout) == nil)
            #expect(coordinator.createViewModel(for: .exercise) == nil)
        }
    }
    
    @Test func workoutsOpenInTheTabTheyWereTappedIn() throws {
        let item = try builtIn("fight-pace")
        let routine = WorkoutItem.routine(Routine(id: UUID(), name: "Mine", exerciseIDs: [2], createdAt: .distantPast))
        
        try first(.home, as: HomeViewModel<Screen>.self).openWorkout(item)
        try first(.workouts, as: WorkoutsViewModel<Screen>.self).openWorkout(item)
        try first(.routines, as: RoutinesViewModel<Screen>.self).openWorkout(routine)
        
        #expect(try top(.home, as: WorkoutViewModel<Screen>.self).item == item)
        #expect(try top(.workouts, as: WorkoutViewModel<Screen>.self).item == item)
        #expect(try top(.routines, as: WorkoutViewModel<Screen>.self).item == routine)
        #expect(stack(.log).isEmpty)
    }
    
    @Test func searchOpensWorkoutsAndExercises() throws {
        try first(.log, as: LogViewModel<Screen>.self).openSearch()
        let search = try top(.log, as: SearchViewModel<Screen>.self)
        
        search.openWorkout(try builtIn("mat-basics"))
        #expect(stack(.log) == [.search, .workout])
        tabs.coordinator(for: .log).navigateBack()
        
        search.openExercise(sprawl)
        #expect(stack(.log) == [.search, .exercise])
        #expect(try top(.log, as: ExerciseViewModel<Screen>.self).exercise == sprawl)
    }
    
    @Test func profileOpensFavoritesWhichOpenWorkoutsAndExercises() throws {
        try first(.home, as: HomeViewModel<Screen>.self).openProfile()
        try top(.home, as: ProfileViewModel<Screen>.self).openFavorites()
        let favorites = try top(.home, as: FavoritesViewModel<Screen>.self)
        
        favorites.openWorkout(try builtIn("mat-basics"))
        #expect(stack(.home) == [.profile, .favorites, .workout])
        tabs.coordinator(for: .home).navigateBack()
        
        favorites.openExercise(sprawl)
        #expect(stack(.home) == [.profile, .favorites, .exercise])
    }
    
    @Test func editProfileGoesBackToProfileOnce() throws {
        try InjectableContainer.withContainer(.makePreview()) {
            try first(.home, as: HomeViewModel<Screen>.self).openProfile()
            try top(.home, as: ProfileViewModel<Screen>.self).openEditProfile()
            #expect(stack(.home) == [.profile, .editProfile])
            let edit = try top(.home, as: EditProfileViewModel<Screen>.self)
        
            edit.eventSubject.send(.finished)
            edit.eventSubject.send(.finished)
        
            #expect(stack(.home) == [.profile])
        }
    }
    
    @Test func aDoubleTapOpensAScreenOnce() throws {
        let home = try first(.home, as: HomeViewModel<Screen>.self)
        home.openWorkout(try builtIn("mat-basics"))
        home.openWorkout(try builtIn("mat-basics"))
        #expect(stack(.home) == [.workout])
        
        let workout = try top(.home, as: WorkoutViewModel<Screen>.self)
        workout.openExercise(bridge)
        workout.openExercise(bridge)
        #expect(stack(.home) == [.workout, .exercise])
        
        let log = try first(.log, as: LogViewModel<Screen>.self)
        log.openSearch()
        log.openSearch()
        #expect(stack(.log) == [.search])
        
        let flow = try openFlow()
        #expect(try openFlow() === flow)
    }
    
    // MARK: - Create flow
    
    @Test func theDraftKeepsTheOrderOfTapping() {
        let draft = RoutineDraft()
        #expect(!draft.canGoOn)
        draft.toggle(11)
        draft.toggle(2)
        draft.toggle(5)
        draft.toggle(2)
        #expect(draft.exerciseIDs == [11, 5])
        #expect(draft.position(of: 5) == 2)
        #expect(draft.position(of: 2) == nil)
        #expect(draft.canGoOn)
    }
    
    @Test func theDraftNeedsANameToBeSaved() {
        let draft = RoutineDraft()
        draft.name = "Mine"
        #expect(!draft.canSave)
        draft.toggle(1)
        #expect(draft.canSave)
        draft.name = "  \n"
        #expect(!draft.canSave)
    }
    
    @Test func nextNeedsAnExercise() throws {
        let flow = try openFlow()
        let pick = try firstStep(of: flow)
        pick.goOn()
        #expect(flow.observablePath.viewModelStack.isEmpty)
        pick.draft.toggle(1)
        pick.goOn()
        pick.goOn()
        #expect(flow.observablePath.pathIdStack == ["nameRoutine#0"])
        #expect(stack(.routines).isEmpty)
    }
    
    @Test func goingBackAndForwardKeepsEverything() throws {
        let flow = try openFlow()
        let pick = try firstStep(of: flow)
        pick.draft.toggle(11)
        pick.goOn()
        try secondStep(of: flow).draft.name = "Morning"
        
        flow.navigateBack()
        #expect(pick.draft.exerciseIDs == [11])
        pick.draft.toggle(2)
        pick.goOn()
        
        let name = try secondStep(of: flow)
        #expect(name.draft.name == "Morning")
        #expect(name.draft.exerciseIDs == [11, 2])
    }
    
    @Test func savingSavesOnceAndClosesTheFlow() throws {
        let container = InjectableContainer.makePreview()
        let store = container.resolve(AppDataStore.self)
        try InjectableContainer.withContainer(container) {
            let flow = try openFlow()
            let pick = try firstStep(of: flow)
            pick.draft.toggle(11)
            pick.draft.toggle(2)
            pick.goOn()
            let name = try secondStep(of: flow)
            name.save()
            #expect(store.routines.isEmpty)
            
            name.draft.name = " Morning "
            name.save()
            name.save()
            
            #expect(store.routines.map(\.name) == ["Morning"])
            #expect(store.routines.first?.exerciseIDs == [11, 2])
            #expect(tabs.coordinator(for: .routines).observablePath.fullCoverViewModel == nil)
            #expect(tabs.coordinator(for: .routines).observablePath.fullCover == nil)
            #expect(try openFlow().draft.exerciseIDs.isEmpty)
        }
    }
    
    @Test func cancelClosesTheFlowFromBothStepsAndSavesNothing() throws {
        let container = InjectableContainer.makePreview()
        let store = container.resolve(AppDataStore.self)
        try InjectableContainer.withContainer(container) {
            let path = tabs.coordinator(for: .routines).observablePath
            var flow = try openFlow()
            try firstStep(of: flow).draft.toggle(1)
            try firstStep(of: flow).cancel()
            #expect(path.fullCoverViewModel == nil)
            
            flow = try openFlow()
            #expect(flow.draft.exerciseIDs.isEmpty)
            try firstStep(of: flow).draft.toggle(1)
            try firstStep(of: flow).goOn()
            try secondStep(of: flow).draft.name = "Mine"
            try secondStep(of: flow).cancel()
            #expect(path.fullCoverViewModel == nil)
            #expect(store.routines.isEmpty)
        }
    }
}
