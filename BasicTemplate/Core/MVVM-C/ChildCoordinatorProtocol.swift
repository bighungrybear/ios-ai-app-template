//
//  ChildCoordinatorProtocol.swift
//  BasicTemplate
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation
import Combine

/// Protocol for a child coordinator (subcoordinator): a coordinator that runs a flow for a
/// parent coordinator. A flow is a group of screens with a start and an end, such as onboarding,
/// sign in or checkout.
///
/// A child coordinator is built like `AppCoordinator`: its own `ScreenId` enum, `buildView`,
/// `createViewModel` and factory methods. It has its own navigation stack, so the parent shows it
/// as a sheet or full screen cover. It reports back to the parent with events, the same way
/// a ViewModel reports to its coordinator.
///
/// HOW TO ADD A CHILD COORDINATOR:
/// ===============================
///
/// Step 1: Create the Child Coordinator
/// ------------------------------------
/// Create Coordinator/MyFlowCoordinator.swift, built like AppCoordinator.swift:
/// - Must conform to ChildCoordinatorProtocol
/// - Must have its own ScreenId enum with the flow's screens (Example: case welcome, permissions)
/// - Must have Event type: what the flow tells its parent (Example: case finished)
/// - Must have: observablePath, eventSubject properties
/// - Add each screen the same way as in AppCoordinator (buildView, createViewModel, factory method)
/// - Tell the parent the flow is done using: eventSubject.send(.finished)
///
/// Step 2: Add Screen ID in the Parent
/// -----------------------------------
/// Add one case for the whole flow to the parent's ScreenId enum.
/// Example: case myFlow
///
/// Step 3: Register in the Parent's buildView
/// ------------------------------------------
///   case .myFlow:
///       ChildCoordinatorScreen<ScreenId, MyFlowCoordinator>.from(viewModel: viewModel)
///
/// Step 4: Register in the Parent's createViewModel
/// ------------------------------------------------
///   case .myFlow:
///       return createMyFlowViewModel()
///
/// Step 5: Create Factory Method in the Parent
/// -------------------------------------------
///   private func createMyFlowViewModel() -> ChildCoordinatorViewModel<ScreenId, MyFlowCoordinator> {
///       var viewModel = ChildCoordinatorViewModel<ScreenId, MyFlowCoordinator>(
///           screenId: .myFlow,
///           child: MyFlowCoordinator()
///       )
///       subscribeToViewModelEvents(&viewModel) { [weak self] event in
///           switch event {
///           case .finished:
///               // Use dismissSheet() if you present the flow as a sheet
///               self?.dismissFullCover()
///           }
///       }
///       return viewModel
///   }
///
/// Step 6: Start the Flow
/// ----------------------
/// Present it like any other screen: presentFullCover(to: .myFlow) or presentSheet(to: .myFlow),
/// and dismiss it the same way in Step 5: dismissFullCover() or dismissSheet().
/// Do not push it with navigate(to:): SwiftUI does not support a NavigationStack inside another one.
///
/// For a detailed guide, see Doc/COORDINATOR_GUIDE.md
protocol ChildCoordinatorProtocol: CoordinatorProtocol {
    /// Associated type for events the flow sends to its parent
    associatedtype EventType
    
    /// Internal event subject for Combine-based event publishing.
    /// The parent subscribes to it through `ChildCoordinatorViewModel`
    var eventSubject: PassthroughSubject<EventType, Never> { get }
}
