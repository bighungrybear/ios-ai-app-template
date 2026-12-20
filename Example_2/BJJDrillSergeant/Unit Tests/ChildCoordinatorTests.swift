//
//  ChildCoordinatorTests.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// A parent coordinator that runs a two-screen child flow in a full screen cover,
// the way an app adds onboarding or sign in.

import SwiftUI
import Combine
import Testing
@testable import BJJDrillSergeant

/// The flow: two screens, then it tells its parent it is done
@MainActor
private final class FlowCoordinator<ParentScreenId: ScreenIdentifiable>: ChildCoordinatorProtocol {
    
    enum ScreenId: String, ScreenIdentifiable {
        case first
        case second
    }
    
    /// What the flow tells its parent
    enum Event {
        case finished
    }
    
    /// The flow's screen identifier in the parent's ScreenId enum
    let screenId: ParentScreenId
    
    let observablePath = ObservablePath<ScreenId>()
    let eventSubject = PassthroughSubject<Event, Never>()
    var cancellables = Set<AnyCancellable>()
    
    init(screenId: ParentScreenId) {
        self.screenId = screenId
        observablePath.rootViewModelCreate = { [weak self] in
            return self?.createViewModel(for: .first)
        }
    }
    
    @ViewBuilder
    func buildView(viewModel: (any ScreenViewModel)?) -> some View {
        EmptyView()
    }
    
    func createViewModel(for destination: ScreenId) -> (any ScreenViewModel)? {
        ScreenIdViewModel<ScreenId>(screenId: destination)
    }
}

/// The parent: registers the flow in the same four places as a screen
@MainActor
private final class ParentCoordinator: CoordinatorProtocol {
    
    enum ScreenId: String, ScreenIdentifiable {
        case home
        case flow
    }
    
    let observablePath = ObservablePath<ScreenId>()
    
    @ViewBuilder
    func buildView(viewModel: (any ScreenViewModel)?) -> some View {
        switch viewModel?.screenId as? ScreenId {
        case .flow:
            ChildCoordinatorScreen<FlowCoordinator<ScreenId>>.from(viewModel: viewModel)
        default:
            EmptyView()
        }
    }
    
    func createViewModel(for destination: ScreenId) -> (any ScreenViewModel)? {
        switch destination {
        case .home:
            return ScreenIdViewModel<ScreenId>(screenId: .home)
        case .flow:
            return createFlowViewModel()
        }
    }
    
    private func createFlowViewModel() -> FlowCoordinator<ScreenId> {
        var viewModel = FlowCoordinator<ScreenId>(screenId: .flow)
        
        subscribeToViewModelEvents(&viewModel) { [weak self] event in
            switch event {
            case .finished:
                self?.dismissFullCover()
            }
        }
        
        return viewModel
    }
}

@MainActor
struct ChildCoordinatorTests {
    
    private typealias Flow = FlowCoordinator<ParentCoordinator.ScreenId>
    
    /// Presents the flow and returns its child coordinator, which is the parent's view model for it
    private func presentFlow(in parent: ParentCoordinator) throws -> Flow {
        parent.presentFullCover(to: .flow)
        return try #require(parent.observablePath.fullCoverViewModel as? Flow)
    }
    
    @Test func theParentPresentsTheFlowLikeAScreen() throws {
        let parent = ParentCoordinator()
        let child = try presentFlow(in: parent)
        
        #expect(parent.observablePath.fullCover?.id == "flow")
        #expect(child.screenId == .flow)
        #expect(child.observablePath.rootViewModel?.screenId as? Flow.ScreenId == .first)
    }
    
    @Test func theFlowHasItsOwnStack() throws {
        let parent = ParentCoordinator()
        let child = try presentFlow(in: parent)
        
        child.navigate(to: .second)
        
        #expect(child.observablePath.pathIdStack == ["second#0"])
        #expect(parent.observablePath.pathIdStack.isEmpty)
    }
    
    @Test func theParentDismissesTheFlowWhenItFinishes() throws {
        let parent = ParentCoordinator()
        let child = try presentFlow(in: parent)
        
        child.eventSubject.send(.finished)
        
        #expect(parent.observablePath.fullCoverViewModel == nil)
        #expect(parent.observablePath.fullCover == nil)
    }
    
    @Test func aSwipedAwaySheetReleasesTheFlow() {
        let parent = ParentCoordinator()
        parent.presentSheet(to: .flow)
        weak let child = parent.observablePath.sheetViewModel as? Flow
        #expect(child != nil)
        
        // What SwiftUI does when the user swipes the sheet down
        parent.observablePath.sheet = nil
        
        #expect(parent.observablePath.sheetViewModel == nil)
        #expect(child == nil)
    }
}
