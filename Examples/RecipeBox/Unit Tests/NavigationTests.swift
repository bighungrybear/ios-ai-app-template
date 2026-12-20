//
//  NavigationTests.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// AppCoordinator with the real screens: Home to a recipe, and the cooking flow in each
// presentation style.

import Foundation
import Combine
import Testing
@testable import RecipeBox

/// Every test body is synchronous and on the main actor, so `withContainer` is safe here: no other
/// main actor test can run while the container is swapped.
@MainActor
struct NavigationTests {
    
    private typealias ScreenId = AppCoordinator.ScreenId
    private typealias Flow = CookingCoordinator<ScreenId>
    private typealias StepViewModel = CookingStepViewModel<Flow.ScreenId>
    
    private let coordinator = AppCoordinator()
    private let container = InjectableContainer()
    private let defaults = FakeUserDefaultsService()
    private let store = AppDataStore()
    
    private let recipe = Recipe(
        id: "toast", name: "Toast", summary: "", servings: 1, prepMinutes: 1, cookMinutes: 2, difficulty: .easy,
        ingredients: [],
        steps: [
            RecipeStep(id: "s1", instruction: "Slice", timerSeconds: nil),
            RecipeStep(id: "s2", instruction: "Toast", timerSeconds: nil)
        ]
    )
    
    init() {
        container.store(defaults as UserDefaultsServiceProtocol)
        container.store(store)
        container.store(InMemoryRecipeService(delay: .zero, defaults: defaults) as RecipeServiceProtocol)
    }
    
    // MARK: Helpers
    
    private var path: ObservablePath<ScreenId> {
        coordinator.observablePath
    }
    
    private func withContainer(_ body: () throws -> Void) rethrows {
        try InjectableContainer.withContainer(container, perform: body)
    }
    
    /// Opens the recipe from Home and returns its detail view model
    private func openRecipe() throws -> RecipeDetailViewModel<ScreenId> {
        let home = try #require(path.rootViewModel as? HomeViewModel<ScreenId>)
        home.openRecipe(recipe)
        return try #require(path.viewModelStack.last as? RecipeDetailViewModel<ScreenId>)
    }
    
    /// The view model in the slot of one style
    private func presented(as style: CookingPresentation) -> (any ScreenViewModel)? {
        switch style {
        case .sheet: return path.sheetViewModel
        case .fullScreen: return path.fullCoverViewModel
        case .overlay: return coordinator.overlay.viewModel
        }
    }
    
    /// The styles whose slot is filled
    private var filledSlots: [CookingPresentation] {
        CookingPresentation.allCases.filter { presented(as: $0) != nil }
    }
    
    private func flow(in style: CookingPresentation) throws -> Flow {
        try #require(presented(as: style) as? Flow)
    }
    
    private func begin(_ flow: Flow) throws {
        try #require(flow.observablePath.rootViewModel as? CookingPrepareViewModel<Flow.ScreenId>).begin()
    }
    
    private func step(_ flow: Flow) throws -> StepViewModel {
        try #require(flow.observablePath.viewModelStack.last as? StepViewModel)
    }
    
    // MARK: Home to detail
    
    @Test func openingARecipePushesItsDetail() throws {
        try withContainer {
            let detail = try openRecipe()
            #expect(detail.recipe == recipe)
            #expect(path.pathIdStack == ["recipeDetail#0"])
            #expect(filledSlots.isEmpty)
        }
    }
    
    @Test func aSecondTapOnARowDoesNotPushTwice() throws {
        try withContainer {
            _ = try openRecipe()
            _ = try openRecipe()
            #expect(path.pathIdStack == ["recipeDetail#0"])
        }
    }
    
    @Test(arguments: [AppCoordinator.ScreenId.recipeDetail, .cooking])
    func aScreenThatNeedsARecipeIsNotBuiltFromItsIdAlone(screenId: AppCoordinator.ScreenId) {
        withContainer {
            #expect(coordinator.createViewModel(for: screenId) == nil)
        }
    }
    
    // MARK: Presenting the cooking flow
    
    @Test(arguments: CookingPresentation.allCases)
    func cookingFillsOnlyTheSlotOfTheSavedStyle(style: CookingPresentation) throws {
        try withContainer {
            // The style is read when cooking starts, not when the recipe opens
            let detail = try openRecipe()
            style.save(to: defaults)
            
            detail.startCookingTapped()
            
            #expect(filledSlots == [style])
            #expect(presented(as: style) is Flow)
            #expect(path.pathIdStack == ["recipeDetail#0"])
        }
    }
    
    @Test func cookingOpensFullScreenWhenNothingIsSaved() throws {
        try withContainer {
            try openRecipe().startCookingTapped()
            #expect(filledSlots == [.fullScreen])
        }
    }
    
    @Test(arguments: CookingPresentation.allCases, [Flow.Event.finished, .closed])
    func theEndOfTheFlowEmptiesItsSlot(style: CookingPresentation, event: CookingCoordinator<AppCoordinator.ScreenId>.Event) throws {
        try withContainer {
            style.save(to: defaults)
            try openRecipe().startCookingTapped()
            
            try flow(in: style).eventSubject.send(event)
            
            #expect(filledSlots.isEmpty)
            // SwiftUI shows the sheet and the cover from these
            #expect(path.sheet == nil)
            #expect(path.fullCover == nil)
            #expect(path.pathIdStack == ["recipeDetail#0"])
        }
    }
    
    @Test(arguments: CookingPresentation.allCases, CookingPresentation.allCases)
    func changingTheSettingMeanwhileDoesNotChangeHowTheFlowCloses(
        style: CookingPresentation,
        newStyle: CookingPresentation
    ) throws {
        try withContainer {
            style.save(to: defaults)
            let detail = try openRecipe()
            detail.startCookingTapped()
            newStyle.save(to: defaults)
            
            try flow(in: style).eventSubject.send(.closed)
            #expect(filledSlots.isEmpty)
            
            detail.startCookingTapped()
            #expect(filledSlots == [newStyle])
        }
    }
    
    @Test(arguments: CookingPresentation.allCases)
    func aSecondTapOnStartCookingKeepsTheFirstFlow(style: CookingPresentation) throws {
        try withContainer {
            style.save(to: defaults)
            let detail = try openRecipe()
            detail.startCookingTapped()
            let first = try flow(in: style)
            
            detail.startCookingTapped()
            
            #expect(filledSlots == [style])
            #expect(try flow(in: style) === first)
        }
    }
    
    // MARK: Resuming
    
    @Test(arguments: CookingPresentation.allCases)
    func closingOnAStepResumesThereAndFinishingStartsOver(style: CookingPresentation) throws {
        try withContainer {
            style.save(to: defaults)
            let detail = try openRecipe()
            #expect(detail.buttonTitle == "Start cooking")
            detail.startCookingTapped()
            let first = try flow(in: style)
            try begin(first)
            try step(first).next()
            try step(first).close()
            #expect(filledSlots.isEmpty)
            #expect(detail.buttonTitle == "Resume cooking")
            
            detail.startCookingTapped()
            let resumed = try flow(in: style)
            #expect(resumed !== first)
            #expect(try step(resumed).stepIndex == 1)
            
            try step(resumed).next()
            try #require(
                resumed.observablePath.viewModelStack.last as? CookingFinishedViewModel<Flow.ScreenId>
            ).done()
            #expect(filledSlots.isEmpty)
            #expect(detail.buttonTitle == "Start cooking")
        }
    }
    
    // MARK: Memory
    
    @Test(arguments: CookingPresentation.allCases)
    func theFlowIsReleasedWhenItCloses(style: CookingPresentation) throws {
        try withContainer {
            style.save(to: defaults)
            try openRecipe().startCookingTapped()
            weak let flow = presented(as: style) as? Flow
            #expect(flow != nil)
            
            flow?.eventSubject.send(.closed)
            
            #expect(flow == nil)
        }
    }
}
