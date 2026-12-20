//
//  AppCoordinator.swift
//  BasicTemplate
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation
import SwiftUI
import Combine

/// Main coordinator managing navigation flow and ViewModel lifecycle
/// 
/// HOW TO ADD A NEW SCREEN:
/// ========================
/// 
/// Step 1: Add Screen ID
/// ---------------------
/// Add your new screen case to the ScreenId enum below.
/// Example: case myNewScreen
///
/// Step 2: Create ViewModel
/// ------------------------
/// IMPORTANT: Each screen must have its own folder in ViewsAndViewModels/
/// 
/// 1. Create folder: ViewsAndViewModels/MyNewScreen/
/// 2. Create file: ViewsAndViewModels/MyNewScreen/MyNewViewModel.swift
/// - Must conform to ScreenViewModel protocol
/// - Must have Event type (enum or struct)
/// - Must have: screenId, eventSubject, cancellables properties
/// - Emit events using: eventSubject.send(.someEvent)
///
/// Step 3: Create View
/// --------------------
/// Create ViewsAndViewModels/MyNewScreen/MyNewScreen.swift
/// (Same folder as ViewModel)
/// - Must conform to ScreenView protocol
/// - Must have: typealias ViewModelType = MyNewViewModel<ScreenId>
/// - Must have: init(viewModel: MyNewViewModel<ScreenId>)
///
/// Step 4: Register in buildView
/// ----------------------------------------------
/// Add case to buildView method:
///   case .myNewScreen:
///       MyNewScreen<ScreenId>.from(viewModel: viewModel)
///
/// Step 5: Register in createViewModel
/// ------------------------------------------------------
/// Add case to createViewModel method:
///   case .myNewScreen:
///       return createMyNewViewModel()
///
/// Step 6: Create Factory Method
/// --------------------------------------------------
/// Add factory method:
///   private func createMyNewViewModel() -> MyNewViewModel<ScreenId> {
///       var viewModel = MyNewViewModel<ScreenId>(screenId: .myNewScreen)
///       subscribeToViewModelEvents(&viewModel) { [weak self] event in
///           switch event {
///           case .navigateToSomewhere:
///               self?.navigate(to: .someScreen)
///           case .dismissed:
///               self?.navigateBack()
///           }
///       }
///       return viewModel
///   }
///
/// A flow with its own start and end (onboarding, sign in) can run in a child coordinator instead.
/// See Core/MVVM-C/ChildCoordinatorProtocol.swift
///
/// For a detailed guide, see Doc/COORDINATOR_GUIDE.md
final class AppCoordinator: CoordinatorProtocol {
    
    // MARK: Type
    
    /// Navigation destinations in the app flow
    ///
    /// ADD NEW SCREEN ID HERE:
    /// Add your new screen case to this enum. Must be a String-backed enum.
    /// Example: case myNewScreen
    enum ScreenId: String, ScreenIdentifiable {
        /// The root screen
        case home
        
        /// Get ScreenPath from a String identifier
        static func from(idString: String) -> ScreenId? {
            ScreenId(rawValue: idString)
        }
    }
    
    // MARK: Properties
    
    /// Observable navigation path wrapper for SwiftUI binding
    let observablePath = ObservablePath<ScreenId>()
    
    /// The screen at the bottom of the stack
    let root: ScreenId
    
    // MARK: Lifecycle
    
    /// - Parameter root: The first screen.
    init(root: ScreenId = .home) {
        self.root = root
        // Creates the initial screen when the app launches
        observablePath.rootViewModelCreate = { [weak self] in
            return self?.createViewModel(for: root)
        }
    }
    
    // MARK: Methods
    
    /// Builds the view for a view model.
    ///
    /// ADD NEW SCREEN VIEW HERE:
    /// Add a case for your new screen that calls YourScreen<ScreenId>.from(viewModel: viewModel)
    @ViewBuilder
    func buildView(viewModel: (any ScreenViewModel)?) -> some View {
        switch viewModel?.screenId as? ScreenId {
        case .home:
            HomeScreen<ScreenId>.from(viewModel: viewModel)
        default:
            EmptyView()
        }
    }
}

// MARK: ViewModel Factory
extension AppCoordinator {
    
    /// Creates the ViewModel for a ScreenId destination
    ///
    /// ADD NEW SCREEN VIEWMODEL CREATION HERE:
    /// Add a case that returns your factory method: return createMyNewViewModel()
    ///
    /// Required by CoordinatorProtocol
    func createViewModel(for destination: ScreenId) -> (any ScreenViewModel)? {
        switch destination {
        case .home:
            return createHomeViewModel()
        }
    }
    
    // MARK: - ViewModel Factory Methods
    //
    // ADD NEW VIEWMODEL FACTORY METHODS HERE:
    // Create a private factory method for each screen that:
    // 1. Creates the ViewModel instance
    // 2. Subscribes to events using subscribeToViewModelEvents
    // 3. Handles navigation based on events
    // 4. Returns the ViewModel
    
    private func createHomeViewModel() -> HomeViewModel<ScreenId> {
        let viewModel = HomeViewModel<ScreenId>(screenId: .home)
        
        // Home has no events yet. Add a case to HomeViewModel.Event, then add the call here
        // (and change `let` to `var`) with a handler for it, for example:
        // subscribeToViewModelEvents(&viewModel) { [weak self] event in
        //     guard let self else { return }
        //     switch event {
        //     case .openDetail(let id):
        //         push(createDetailViewModel(id: id))
        //     }
        // }
        
        return viewModel
    }
}
