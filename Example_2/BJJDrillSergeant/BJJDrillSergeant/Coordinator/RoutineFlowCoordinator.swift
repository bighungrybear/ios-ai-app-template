//
//  RoutineFlowCoordinator.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI
import Combine

/// Child coordinator for creating a routine: pick exercises, then name and save.
///
/// `AppCoordinator` presents it as a full screen cover and dismisses it when it sends an event.
final class RoutineFlowCoordinator<ParentScreenId: ScreenIdentifiable>: ChildCoordinatorProtocol {
    
    // MARK: Type
    
    enum ScreenId: String, ScreenIdentifiable {
        case pickExercises
        case nameRoutine
    }
    
    /// What the flow tells its parent
    enum Event {
        /// The routine was saved
        case finished
        case cancelled
    }
    
    // MARK: Properties
    
    /// The flow's case in the parent's ScreenId enum
    let screenId: ParentScreenId
    
    let observablePath = ObservablePath<ScreenId>()
    let eventSubject = PassthroughSubject<Event, Never>()
    var cancellables = Set<AnyCancellable>()
    
    /// Shared by both steps, so going back and forward keeps everything
    let draft = RoutineDraft()
    
    // MARK: Lifecycle
    
    init(screenId: ParentScreenId) {
        self.screenId = screenId
        observablePath.rootViewModelCreate = { [weak self] in
            return self?.createViewModel(for: .pickExercises)
        }
    }
    
    // MARK: Methods
    
    @ViewBuilder
    func buildView(viewModel: (any ScreenViewModel)?) -> some View {
        switch viewModel?.screenId as? ScreenId {
        case .pickExercises:
            PickExercisesScreen<ScreenId>.from(viewModel: viewModel)
        case .nameRoutine:
            NameRoutineScreen<ScreenId>.from(viewModel: viewModel)
        case nil:
            EmptyView()
        }
    }
}

// MARK: ViewModel Factory
extension RoutineFlowCoordinator {
    
    func createViewModel(for destination: ScreenId) -> (any ScreenViewModel)? {
        switch destination {
        case .pickExercises: createPickExercisesViewModel()
        case .nameRoutine: createNameRoutineViewModel()
        }
    }
    
    private func createPickExercisesViewModel() -> PickExercisesViewModel<ScreenId> {
        var viewModel = PickExercisesViewModel<ScreenId>(screenId: .pickExercises, draft: draft)
        subscribeToViewModelEvents(&viewModel) { [weak self] event in
            switch event {
            case .next: self?.navigate(to: .nameRoutine)
            case .cancelled: self?.eventSubject.send(.cancelled)
            }
        }
        return viewModel
    }
    
    private func createNameRoutineViewModel() -> NameRoutineViewModel<ScreenId> {
        var viewModel = NameRoutineViewModel<ScreenId>(screenId: .nameRoutine, draft: draft)
        subscribeToViewModelEvents(&viewModel) { [weak self] event in
            switch event {
            case .finished: self?.eventSubject.send(.finished)
            case .cancelled: self?.eventSubject.send(.cancelled)
            }
        }
        return viewModel
    }
}
