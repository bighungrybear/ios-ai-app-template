//
//  CoordinatorProtocol.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI
import Combine

/// Protocol defining coordinator responsibilities for navigation and view building
protocol CoordinatorProtocol: Observable  {
    associatedtype SomeView: View
    associatedtype PathView: View
    associatedtype SheetView: View
    associatedtype FullCoverView: View
    
    /// Screen identifier enum - must be a String-backed enum
    associatedtype ScreenId: ScreenIdentifiable
    
    /// Observable path for navigation stack binding
    var observablePath: ObservablePath<ScreenId> { get }
    
    /// Creates a ViewModel for the given destination
    func createViewModel(for destination: ScreenId) -> (any ScreenViewModel)?
    
    /// Build the view for a given destination
    @ViewBuilder
    func buildView(viewModel: (any ScreenViewModel)?) -> SomeView
    
    @ViewBuilder
    func buildPathDestinationScreen(for pathItem: String) -> PathView
    
    @ViewBuilder
    func buildSheet() -> SheetView
    
    @ViewBuilder
    func buildFullCover() -> FullCoverView
    
    // MARK: Navigation Methods
    
    /// Navigate to a destination with intelligent ViewModel checking
    /// Prevents unnecessary ViewModel recreation when navigating to the same screen
    func navigate(to destination: ScreenId, allowDuplicate: Bool)
    
    /// Navigate back by removing the last ViewModel from the navigation path
    /// Prevents UI re-evaluation by keeping current screen if path is already empty
    func navigateBack()
    
    /// Navigate back to a specific screen by removing ViewModels until reaching the target
    func navigateBack(to screenPath: ScreenId)
    
    /// Navigate to root by removing all ViewModels from the navigation path
    /// Returns to the root view
    func navigateToRoot()
    
    // MARK: Sheet and Full Cover Methods
    
    /// Present a sheet with the given destination
    func presentSheet(to destination: ScreenId)
    /// Present a sheet with the given destination using a custom animation
    func presentSheet(to destination: ScreenId, animation: Animation)
    
    /// Present a full screen cover with the given destination
    func presentFullCover(to destination: ScreenId)
    
    /// Dismiss the currently presented sheet
    func dismissSheet()
    
    /// Dismiss the currently presented full screen cover
    func dismissFullCover()
    
    // MARK: Routes with parameters
    
    /// Push a view model the coordinator already built, for screens that need parameters
    /// (`DetailViewModel(screenId: .detail, id: id)`).
    func push(_ viewModel: any ScreenViewModel)
    
    /// Present a view model the coordinator already built as a sheet.
    func presentSheet(_ viewModel: any ScreenViewModel)
    
    /// Present a view model the coordinator already built as a full screen cover.
    func presentFullCover(_ viewModel: any ScreenViewModel)
}

extension CoordinatorProtocol {
    /// Build the appropriate view for the given destination
    @ViewBuilder
    func buildPathDestinationScreen(for pathItem: String) -> some View {
        // Each path entry carries its stack position, so duplicates find their own view model
        if let viewModel = observablePath.viewModel(forEntry: pathItem) {
            buildView(viewModel: viewModel)
                .id(ObjectIdentifier(viewModel as AnyObject))
        } else {
            // Unknown Screen
            EmptyView()
        }
    }
    
    @ViewBuilder
    func buildSheet() -> some View {
        if let viewModel = observablePath.sheetViewModel {
            buildView(viewModel: viewModel)
        } else {
            // Unknown Screen
            EmptyView()
        }
    }
    
    @ViewBuilder
    func buildFullCover() -> some View {
        if let viewModel = observablePath.fullCoverViewModel {
            buildView(viewModel: viewModel)
        } else {
            // Unknown Screen
            EmptyView()
        }
    }
}

extension CoordinatorProtocol {
    
    // MARK: ViewModel Event Subscription
    
    /// Generic subscription helper for ViewModel events
    /// Stores the cancellable in the ViewModel's cancellables set
    func subscribeToViewModelEvents<T: ScreenViewModel>(
        _ viewModel: inout T,
        handler: @escaping (T.EventType) -> Void
    ) {
        viewModel.eventPublisher
            .sink { event in
                handler(event)
            }
            .store(in: &viewModel.cancellables)
    }
    
    // MARK: Navigation Methods - Default Implementations
    
    /// Navigate to a destination with intelligent ViewModel checking
    /// Prevents unnecessary ViewModel recreation when navigating to the same screen
    func navigate(to destination: ScreenId, allowDuplicate: Bool = false) {
        // Navigate if screenPathIdentifier doesn't match (or path.last is empty)
        if !allowDuplicate,
            observablePath.currentPathId == destination {
            return
        }
        
        // Create the ViewModel for this destination
        // Factory methods will handle event subscriptions
        guard let viewModel = createViewModel(for: destination)
        else { return }
        
        push(viewModel)
    }
    
    /// Push a view model the coordinator already built
    func push(_ viewModel: any ScreenViewModel) {
        withAnimation {
            observablePath.append(viewModel)
        }
    }
    
    /// Navigate back by removing the last ViewModel from the navigation path
    /// Prevents UI re-evaluation by keeping current screen if path is already empty
    func navigateBack() {
        guard !observablePath.viewModelStack.isEmpty else { return }
        withAnimation {
            _ = observablePath.removeLast()
        }
    }
    
    /// Navigate back to a specific screen by removing ViewModels until reaching the target
    func navigateBack(to screenPath: ScreenId) {
        withAnimation {
            observablePath.removeLast(to: screenPath)
        }
    }
    
    /// Navigate to root by removing all ViewModels from the navigation path
    /// Returns to the root view
    func navigateToRoot() {
        guard !observablePath.viewModelStack.isEmpty else { return }
        withAnimation {
            observablePath.removeAll()
        }
    }
    
    // MARK: Sheet and Full Cover Methods - Default Implementations
    
    /// Present a sheet with the given destination
    func presentSheet(to destination: ScreenId) {
        presentSheet(to: destination, animation: .default)
    }
    
    /// Present a sheet with the given destination using a custom animation
    func presentSheet(to destination: ScreenId, animation: Animation) {
        guard let viewModel = createViewModel(for: destination)
        else { return }
        
        withAnimation(animation) {
            observablePath.sheetViewModel = viewModel
        }
    }
    
    /// Present a view model the coordinator already built as a sheet
    func presentSheet(_ viewModel: any ScreenViewModel) {
        withAnimation {
            observablePath.sheetViewModel = viewModel
        }
    }
    
    /// Present a full screen cover with the given destination
    func presentFullCover(to destination: ScreenId) {
        // Create the ViewModel for this destination
        // Factory methods will handle event subscriptions
        guard let viewModel = createViewModel(for: destination)
        else { return }
        
        presentFullCover(viewModel)
    }
    
    /// Present a view model the coordinator already built as a full screen cover
    func presentFullCover(_ viewModel: any ScreenViewModel) {
        withAnimation {
            observablePath.fullCoverViewModel = viewModel
        }
    }
    
    /// Dismiss the currently presented sheet
    func dismissSheet() {
        withAnimation {
            observablePath.sheetViewModel = nil
        }
    }
    
    /// Dismiss the currently presented full screen cover
    func dismissFullCover() {
        withAnimation {
            observablePath.fullCoverViewModel = nil
        }
    }
    
    @available(*, deprecated, renamed: "dismissSheet()")
    func dissmissSheet() { dismissSheet() }
    
    @available(*, deprecated, renamed: "dismissFullCover()")
    func dissmissFullCover() { dismissFullCover() }
}


