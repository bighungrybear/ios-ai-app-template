//
//  ChildCoordinatorViewModel.swift
//  BasicTemplate
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation
import Combine

/// The ViewModel a parent coordinator uses for a screen that runs a child coordinator.
///
/// To the parent, a flow is one more screen: it presents this ViewModel like any other
/// (`presentFullCover(to:)`, `presentSheet(to:)`) and subscribes to it with
/// `subscribeToViewModelEvents`, which delivers the events the child sends.
final class ChildCoordinatorViewModel<ScreenId: ScreenIdentifiable, Child: ChildCoordinatorProtocol>: ScreenViewModel {
    
    /// The child's events: what the flow tells its parent
    typealias EventType = Child.EventType
    
    // MARK: - Properties
    
    /// The flow's screen identifier in the parent's ScreenId enum - REQUIRED by ScreenViewModel protocol
    let screenId: ScreenId
    
    /// The child coordinator. It lives as long as the parent keeps this ViewModel
    let child: Child
    
    /// Event subject - the child's own subject, so the parent receives what the child sends
    var eventSubject: PassthroughSubject<Child.EventType, Never> {
        child.eventSubject
    }
    
    /// Cancellables storage
    var cancellables = Set<AnyCancellable>()
    
    // MARK: - Init
    
    init(screenId: ScreenId, child: Child) {
        self.screenId = screenId
        self.child = child
    }
}
