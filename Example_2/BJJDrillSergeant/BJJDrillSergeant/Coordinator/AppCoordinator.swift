//
//  AppCoordinator.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

/// Runs the navigation of one tab: creates its view models and handles their events.
///
/// `TabCoordinator` owns one per tab. Search, Favorites, Profile, Workout and Exercise
/// open in the tab they were opened from.
final class AppCoordinator: CoordinatorProtocol {
    
    // MARK: Type
    
    enum ScreenId: String, ScreenIdentifiable {
        // First screens of the tabs
        case home
        case workouts
        case routines
        case log
        
        // Pushed screens
        case workout
        case exercise
        case search
        case favorites
        case profile
        case editProfile
        
        /// The create-routine flow, run by RoutineFlowCoordinator in a full screen cover
        case createRoutine
    }
    
    // MARK: Properties
    
    let observablePath = ObservablePath<ScreenId>()
    
    /// The screen at the bottom of the stack
    let root: ScreenId
    
    /// Asks for another tab. Set by `TabCoordinator`.
    var onSelectTab: ((AppTab) -> Void)?
    
    // MARK: Lifecycle
    
    /// - Parameter root: The first screen.
    init(root: ScreenId = .home) {
        self.root = root
        observablePath.rootViewModelCreate = { [weak self] in
            return self?.createViewModel(for: root)
        }
    }
    
    // MARK: Methods
    
    /// Builds the view for a view model. First screens draw their own header, so the
    /// navigation bar is hidden there.
    @ViewBuilder
    func buildView(viewModel: (any ScreenViewModel)?) -> some View {
        switch viewModel?.screenId as? ScreenId {
        case .home:
            HomeScreen<ScreenId>.from(viewModel: viewModel)
                .toolbar(.hidden, for: .navigationBar)
        case .workouts:
            WorkoutsScreen<ScreenId>.from(viewModel: viewModel)
                .toolbar(.hidden, for: .navigationBar)
        case .routines:
            RoutinesScreen<ScreenId>.from(viewModel: viewModel)
                .toolbar(.hidden, for: .navigationBar)
        case .log:
            LogScreen<ScreenId>.from(viewModel: viewModel)
                .toolbar(.hidden, for: .navigationBar)
        case .workout:
            WorkoutScreen<ScreenId>.from(viewModel: viewModel)
        case .exercise:
            ExerciseScreen<ScreenId>.from(viewModel: viewModel)
        case .search:
            SearchScreen<ScreenId>.from(viewModel: viewModel)
        case .favorites:
            FavoritesScreen<ScreenId>.from(viewModel: viewModel)
        case .profile:
            ProfileScreen<ScreenId>.from(viewModel: viewModel)
        case .editProfile:
            EditProfileScreen<ScreenId>.from(viewModel: viewModel)
        case .createRoutine:
            ChildCoordinatorScreen<RoutineFlowCoordinator<ScreenId>>.from(viewModel: viewModel)
        case nil:
            EmptyView()
        }
    }
}

// MARK: Routes with parameters
extension AppCoordinator {
    
    /// Does nothing if this workout is already on top, so a quick double tap opens it once.
    func showWorkout(_ item: WorkoutItem) {
        let top = observablePath.viewModelStack.last as? WorkoutViewModel<ScreenId>
        guard top?.item != item else { return }
        push(createWorkoutViewModel(item: item))
    }
    
    /// Does nothing if this exercise is already on top, so a quick double tap opens it once.
    func showExercise(_ exercise: Exercise) {
        let top = observablePath.viewModelStack.last as? ExerciseViewModel<ScreenId>
        guard top?.exercise != exercise else { return }
        push(ExerciseViewModel<ScreenId>(screenId: .exercise, exercise: exercise))
    }
    
    /// Starts the flow with an empty draft, unless it is already open.
    private func showCreateRoutine() {
        guard observablePath.fullCoverViewModel == nil else { return }
        presentFullCover(to: .createRoutine)
    }
}

// MARK: ViewModel Factory
extension AppCoordinator {
    
    func createViewModel(for destination: ScreenId) -> (any ScreenViewModel)? {
        switch destination {
        case .home: createHomeViewModel()
        case .workouts: createWorkoutsViewModel()
        case .routines: createRoutinesViewModel()
        case .log: createLogViewModel()
        case .search: createSearchViewModel()
        case .favorites: createFavoritesViewModel()
        case .profile: createProfileViewModel()
        case .editProfile: createEditProfileViewModel()
        case .createRoutine: createRoutineFlowViewModel()
        case .workout, .exercise: nil // They need an item: use showWorkout(_:) and showExercise(_:)
        }
    }
    
    private func createHomeViewModel() -> HomeViewModel<ScreenId> {
        var viewModel = HomeViewModel<ScreenId>(screenId: .home)
        subscribeToViewModelEvents(&viewModel) { [weak self] event in
            switch event {
            case .openWorkout(let item): self?.showWorkout(item)
            case .openWorkoutsTab: self?.onSelectTab?(.workouts)
            case .openSearch: self?.navigate(to: .search)
            case .openProfile: self?.navigate(to: .profile)
            }
        }
        return viewModel
    }
    
    private func createWorkoutsViewModel() -> WorkoutsViewModel<ScreenId> {
        var viewModel = WorkoutsViewModel<ScreenId>(screenId: .workouts)
        subscribeToViewModelEvents(&viewModel) { [weak self] event in
            switch event {
            case .openWorkout(let item): self?.showWorkout(item)
            case .openSearch: self?.navigate(to: .search)
            case .openProfile: self?.navigate(to: .profile)
            }
        }
        return viewModel
    }
    
    private func createRoutinesViewModel() -> RoutinesViewModel<ScreenId> {
        var viewModel = RoutinesViewModel<ScreenId>(screenId: .routines)
        subscribeToViewModelEvents(&viewModel) { [weak self] event in
            switch event {
            case .openWorkout(let item): self?.showWorkout(item)
            case .createRoutine: self?.showCreateRoutine()
            case .openSearch: self?.navigate(to: .search)
            case .openProfile: self?.navigate(to: .profile)
            }
        }
        return viewModel
    }
    
    private func createLogViewModel() -> LogViewModel<ScreenId> {
        var viewModel = LogViewModel<ScreenId>(screenId: .log)
        subscribeToViewModelEvents(&viewModel) { [weak self] event in
            switch event {
            case .openSearch: self?.navigate(to: .search)
            case .openProfile: self?.navigate(to: .profile)
            }
        }
        return viewModel
    }
    
    private func createWorkoutViewModel(item: WorkoutItem) -> WorkoutViewModel<ScreenId> {
        var viewModel = WorkoutViewModel<ScreenId>(screenId: .workout, item: item)
        subscribeToViewModelEvents(&viewModel) { [weak self] event in
            switch event {
            case .openExercise(let exercise): self?.showExercise(exercise)
            }
        }
        return viewModel
    }
    
    private func createSearchViewModel() -> SearchViewModel<ScreenId> {
        var viewModel = SearchViewModel<ScreenId>(screenId: .search)
        subscribeToViewModelEvents(&viewModel) { [weak self] event in
            switch event {
            case .openWorkout(let item): self?.showWorkout(item)
            case .openExercise(let exercise): self?.showExercise(exercise)
            }
        }
        return viewModel
    }
    
    private func createFavoritesViewModel() -> FavoritesViewModel<ScreenId> {
        var viewModel = FavoritesViewModel<ScreenId>(screenId: .favorites)
        subscribeToViewModelEvents(&viewModel) { [weak self] event in
            switch event {
            case .openWorkout(let item): self?.showWorkout(item)
            case .openExercise(let exercise): self?.showExercise(exercise)
            }
        }
        return viewModel
    }
    
    private func createProfileViewModel() -> ProfileViewModel<ScreenId> {
        var viewModel = ProfileViewModel<ScreenId>(screenId: .profile)
        subscribeToViewModelEvents(&viewModel) { [weak self] event in
            switch event {
            case .openEditProfile: self?.navigate(to: .editProfile)
            case .openFavorites: self?.navigate(to: .favorites)
            }
        }
        return viewModel
    }
    
    private func createEditProfileViewModel() -> EditProfileViewModel<ScreenId> {
        var viewModel = EditProfileViewModel<ScreenId>(screenId: .editProfile)
        subscribeToViewModelEvents(&viewModel) { [weak self] event in
            switch event {
            // Not navigateBack(): a second tap during the animation would also close Profile
            case .finished: self?.navigateBack(to: .profile)
            }
        }
        return viewModel
    }
    
    private func createRoutineFlowViewModel() -> RoutineFlowCoordinator<ScreenId> {
        var viewModel = RoutineFlowCoordinator<ScreenId>(screenId: .createRoutine)
        subscribeToViewModelEvents(&viewModel) { [weak self] event in
            switch event {
            case .finished, .cancelled: self?.dismissFullCover()
            }
        }
        return viewModel
    }
}
