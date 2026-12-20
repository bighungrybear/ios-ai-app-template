//
//  AppCoordinator.swift
//  RecipeBox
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
/// A screen that needs a parameter (the recipe detail screen needs a recipe) differs in two steps:
/// - Step 5: return nil, because a ScreenId carries no parameter
/// - Step 6: give the factory method the parameter, and show the screen with push(_:) instead of
///   navigate(to:). Example: push(createRecipeDetailViewModel(recipe: recipe))
///
/// A flow with its own start and end (onboarding, sign in) can run in a child coordinator instead.
/// See Core/MVVM-C/ChildCoordinatorProtocol.swift, and startCooking(_:) below for an example
///
/// For a detailed guide, see the template's Doc/COORDINATOR_GUIDE.md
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
        /// One recipe. Pushed from Home
        case recipeDetail
        /// The cooking flow, run by `CookingCoordinator`. Presented over the recipe, never pushed
        case cooking
        
        /// Get ScreenPath from a String identifier
        static func from(idString: String) -> ScreenId? {
            ScreenId(rawValue: idString)
        }
    }
    
    // MARK: Properties
    
    /// Observable navigation path wrapper for SwiftUI binding
    let observablePath = ObservablePath<ScreenId>()
    
    /// The screen shown in a card over the app. `AppRootView` draws it
    let overlay = OverlayState()
    
    /// The screen at the bottom of the stack
    let root: ScreenId
    
    /// Looked up each time it is read, so a coordinator can be created before anything is registered
    @InjectableProperty private var defaults: UserDefaultsServiceProtocol
    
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
        case .recipeDetail:
            RecipeDetailScreen<ScreenId>.from(viewModel: viewModel)
        case .cooking:
            ChildCoordinatorScreen<CookingCoordinator<ScreenId>>.from(viewModel: viewModel)
        default:
            EmptyView()
        }
    }
    
    // MARK: Overlay Methods
    
    /// Present a view model the coordinator already built in a card over the app.
    ///
    /// The overlay has no swipe to dismiss and `@Environment(\.dismiss)` does not close it:
    /// call `dismissOverlay()` when the view model sends the event that ends it.
    func presentOverlay(_ viewModel: any ScreenViewModel) {
        withAnimation {
            overlay.present(viewModel)
        }
    }
    
    /// Dismiss the currently presented overlay
    func dismissOverlay() {
        withAnimation {
            overlay.dismiss()
        }
    }
}

// MARK: Cooking Flow
extension AppCoordinator {
    
    /// Start cooking a recipe, or resume it: the flow opens on the saved step by itself.
    ///
    /// Only this extension knows how the flow is shown. The flow is the same in every style.
    private func startCooking(_ recipe: Recipe) {
        // A second tap during the animation must not start a second flow
        guard !isPresenting else { return }
        
        let presentation = CookingPresentation.saved(in: defaults)
        let viewModel = createCookingViewModel(recipe: recipe, presentation: presentation)
        switch presentation {
        case .sheet:
            presentSheet(viewModel)
        case .fullScreen:
            presentFullCover(viewModel)
        case .overlay:
            presentOverlay(viewModel)
        }
    }
    
    /// - Parameter presentation: The style the flow was presented in, not the one saved now
    private func dismissCooking(presentedAs presentation: CookingPresentation) {
        switch presentation {
        case .sheet:
            dismissSheet()
        case .fullScreen:
            dismissFullCover()
        case .overlay:
            dismissOverlay()
        }
    }
    
    /// Whether a sheet, full screen cover or overlay is open
    private var isPresenting: Bool {
        observablePath.sheetViewModel != nil
            || observablePath.fullCoverViewModel != nil
            || overlay.viewModel != nil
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
        case .recipeDetail, .cooking:
            // These need a recipe: use push(createRecipeDetailViewModel(recipe:)) and startCooking(_:)
            return nil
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
        var viewModel = HomeViewModel<ScreenId>(screenId: .home)
        
        subscribeToViewModelEvents(&viewModel) { [weak self] event in
            guard let self else { return }
            switch event {
            case .openRecipe(let recipe):
                // A second tap during the push animation must not push a second screen
                guard observablePath.viewModelStack.isEmpty else { return }
                push(createRecipeDetailViewModel(recipe: recipe))
            }
        }
        
        return viewModel
    }
    
    private func createRecipeDetailViewModel(recipe: Recipe) -> RecipeDetailViewModel<ScreenId> {
        var viewModel = RecipeDetailViewModel<ScreenId>(screenId: .recipeDetail, recipe: recipe)
        
        subscribeToViewModelEvents(&viewModel) { [weak self] event in
            switch event {
            case .startCooking(let recipe):
                self?.startCooking(recipe)
            }
        }
        
        return viewModel
    }
    
    /// - Parameter presentation: The style the flow will be presented in, to dismiss it the same way
    ///   even if the setting changes meanwhile
    private func createCookingViewModel(
        recipe: Recipe,
        presentation: CookingPresentation
    ) -> CookingCoordinator<ScreenId> {
        // A new flow every time: it reads the saved progress when it is created
        var viewModel = CookingCoordinator<ScreenId>(screenId: .cooking, recipe: recipe)
        
        subscribeToViewModelEvents(&viewModel) { [weak self] event in
            switch event {
            case .finished, .closed:
                self?.dismissCooking(presentedAs: presentation)
            }
        }
        
        return viewModel
    }
}
