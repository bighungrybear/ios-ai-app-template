//
//  CookingFlowTests.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

// The cooking flow through its coordinator: moving between steps, saved progress and timers.

import Foundation
import Combine
import Testing
@testable import RecipeBox

@MainActor
struct CookingFlowTests {
    
    private typealias Flow = CookingCoordinator<AppCoordinator.ScreenId>
    private typealias ScreenId = Flow.ScreenId
    private typealias StepViewModel = CookingStepViewModel<ScreenId>
    
    private let store = AppDataStore()
    private let clock = TestClock()
    
    /// Three steps; the second has a timer
    private let recipe = Recipe(
        id: "toast", name: "Toast", summary: "", servings: 1, prepMinutes: 1, cookMinutes: 2, difficulty: .easy,
        ingredients: [Ingredient(id: "bread", name: "Bread", quantity: "1 slice")],
        steps: [
            RecipeStep(id: "s1", instruction: "Slice", timerSeconds: nil),
            RecipeStep(id: "s2", instruction: "Toast", timerSeconds: 120),
            RecipeStep(id: "s3", instruction: "Serve", timerSeconds: nil)
        ]
    )
    
    private func makeFlow(savedStep: Int? = nil) -> Flow {
        store.cookingProgress[recipe.id] = savedStep
        let clock = clock
        return Flow(screenId: .cooking, recipe: recipe, store: store, now: { clock.now })
    }
    
    /// The view model on top of the stack, or the root when the stack is empty
    private func top<T>(of flow: Flow, as type: T.Type = T.self) throws -> T {
        try #require((flow.observablePath.viewModelStack.last ?? flow.observablePath.rootViewModel) as? T)
    }
    
    private func prepare(_ flow: Flow) throws -> CookingPrepareViewModel<ScreenId> {
        try top(of: flow)
    }
    
    private func step(_ flow: Flow) throws -> StepViewModel {
        try top(of: flow)
    }
    
    /// What NavigationStack does for the Back button and the edge swipe: it writes the binding.
    /// The coordinator is not called
    private func systemBack(_ flow: Flow, to count: Int) {
        let pathBinding: ReferenceWritableKeyPath<ObservablePath<ScreenId>, [String]> = \.pathIdStack
        flow.observablePath[keyPath: pathBinding] = Array(flow.observablePath.pathIdStack.prefix(count))
    }
    
    /// The events a flow sends to its parent, in order
    @MainActor
    private final class EventLog {
        var events: [Flow.Event] = []
        private var cancellable: AnyCancellable?
        
        init(_ flow: Flow) {
            cancellable = flow.eventSubject.sink { [weak self] in self?.events.append($0) }
        }
    }
    
    // MARK: Moving between screens
    
    @Test func opensOnPrepareWithNothingSaved() throws {
        let flow = makeFlow()
        #expect(try prepare(flow).recipe == recipe)
        #expect(flow.observablePath.pathIdStack.isEmpty)
        #expect(store.cookingProgress.isEmpty)
    }
    
    @Test func nextPushesEachStepThenFinished() throws {
        let flow = makeFlow()
        try prepare(flow).begin()
        #expect(try step(flow).progressText == "Step 1 of 3")
        #expect(try !step(flow).isLastStep)
        
        try step(flow).next()
        #expect(try step(flow).step.id == "s2")
        try step(flow).next()
        #expect(try step(flow).isLastStep)
        #expect(flow.observablePath.pathIdStack == ["step#0", "step#1", "step#2"])
        
        try step(flow).next()
        #expect(flow.observablePath.pathIdStack == ["step#0", "step#1", "step#2", "finished#3"])
    }
    
    @Test func backPopsOneStep() throws {
        let flow = makeFlow(savedStep: 1)
        try step(flow).back()
        #expect(flow.observablePath.pathIdStack == ["step#0"])
        try step(flow).back()
        #expect(flow.observablePath.pathIdStack.isEmpty)
    }
    
    @Test func secondTapsDuringAnAnimationAreIgnored() throws {
        let flow = makeFlow()
        let prepare = try prepare(flow)
        prepare.begin()
        prepare.begin()
        #expect(flow.observablePath.pathIdStack == ["step#0"])
        
        let first = try step(flow)
        first.next()
        first.next()
        first.back()
        #expect(flow.observablePath.pathIdStack == ["step#0", "step#1"])
    }
    
    @Test func aRecipeWithoutStepsGoesStraightToFinished() throws {
        let empty = Recipe(id: "empty", name: "", summary: "", servings: 1, prepMinutes: 0, cookMinutes: 0,
                           difficulty: .easy, ingredients: [], steps: [])
        let flow = Flow(screenId: .cooking, recipe: empty, store: store)
        try prepare(flow).begin()
        #expect(flow.observablePath.pathIdStack == ["finished#0"])
        #expect(store.cookingProgress.isEmpty)
    }
    
    @Test func ingredientsOpenOverAStepAndCloseBackToIt() throws {
        let flow = makeFlow(savedStep: 1)
        let log = EventLog(flow)
        try step(flow).showIngredients()
        let ingredients = try #require(flow.observablePath.sheetViewModel as? CookingIngredientsViewModel<ScreenId>)
        #expect(ingredients.recipe == recipe)
        
        ingredients.close()
        
        #expect(flow.observablePath.sheetViewModel == nil)
        #expect(flow.observablePath.pathIdStack.count == 2)
        #expect(log.events.isEmpty)
    }
    
    @Test func tickingAnIngredientTwiceClearsIt() throws {
        let prepare = try prepare(makeFlow())
        let bread = recipe.ingredients[0]
        prepare.toggle(bread)
        #expect(prepare.isChecked(bread))
        prepare.toggle(bread)
        #expect(!prepare.isChecked(bread))
    }
    
    // MARK: Progress
    
    @Test func closingOnPrepareSavesNothing() throws {
        let flow = makeFlow()
        let log = EventLog(flow)
        try prepare(flow).close()
        #expect(log.events == [.closed])
        #expect(store.cookingProgress.isEmpty)
    }
    
    @Test func closingOnAStepKeepsItAndTheNextFlowResumesThere() throws {
        let flow = makeFlow()
        let log = EventLog(flow)
        try prepare(flow).begin()
        try step(flow).next()
        try step(flow).close()
        #expect(log.events == [.closed])
        #expect(store.cookingProgress == ["toast": 1])
        
        let resumed = Flow(screenId: .cooking, recipe: recipe, store: store)
        #expect(resumed.observablePath.pathIdStack == ["step#0", "step#1"])
        #expect(resumed.observablePath.viewModelStack.map { ($0 as? StepViewModel)?.stepIndex } == [0, 1])
        #expect(store.cookingProgress == ["toast": 1])
        try step(resumed).back()
        #expect(try step(resumed).stepIndex == 0)
    }
    
    @Test func theFirstStepCountsAsProgress() throws {
        let flow = makeFlow()
        try prepare(flow).begin()
        #expect(store.cookingProgress == ["toast": 0])
        #expect(Flow(screenId: .cooking, recipe: recipe, store: store).observablePath.pathIdStack == ["step#0"])
    }
    
    /// A swiped-away sheet sends no event
    @Test func progressIsKeptWhenTheFlowIsDroppedWithoutClose() throws {
        var flow: Flow? = makeFlow()
        try prepare(#require(flow)).begin()
        try step(#require(flow)).next()
        flow = nil
        #expect(store.cookingProgress == ["toast": 1])
    }
    
    @Test func progressFollowsTheSystemBackButton() throws {
        let flow = makeFlow(savedStep: 2)
        systemBack(flow, to: 2)
        #expect(store.cookingProgress == ["toast": 1])
        // A long press on Back can go back several screens at once
        systemBack(flow, to: 0)
        #expect(store.cookingProgress.isEmpty)
    }
    
    @Test func finishingClearsProgressBeforeDoneIsTapped() throws {
        let flow = makeFlow(savedStep: 2)
        let log = EventLog(flow)
        try step(flow).next()
        #expect(store.cookingProgress.isEmpty)
        #expect(log.events.isEmpty)
        
        let finished: CookingFinishedViewModel<ScreenId> = try top(of: flow)
        finished.done()
        #expect(log.events == [.finished])
        #expect(store.cookingProgress.isEmpty)
    }
    
    @Test func closingTheFinishedScreenLeavesNothingToResume() throws {
        let flow = makeFlow(savedStep: 2)
        let log = EventLog(flow)
        try step(flow).next()
        let finished: CookingFinishedViewModel<ScreenId> = try top(of: flow)
        finished.close()
        #expect(log.events == [.closed])
        #expect(store.cookingProgress.isEmpty)
    }
    
    @Test func goingBackFromFinishedReturnsToTheLastStep() throws {
        let flow = makeFlow(savedStep: 2)
        try step(flow).next()
        systemBack(flow, to: 3)
        #expect(try step(flow).isLastStep)
        #expect(store.cookingProgress == ["toast": 2])
    }
    
    @Test(arguments: [-1, 3, 99])
    func aSavedIndexThatIsNotAStepIsDiscarded(index: Int) {
        let flow = makeFlow(savedStep: index)
        #expect(flow.observablePath.pathIdStack.isEmpty)
        #expect(store.cookingProgress.isEmpty)
    }
    
    @Test func otherRecipesKeepTheirProgress() throws {
        store.cookingProgress["soup"] = 4
        let flow = makeFlow(savedStep: 2)
        try step(flow).next()
        #expect(store.cookingProgress == ["soup": 4])
    }
    
    @Test func theStoreComesFromTheContainerByDefault() throws {
        let container = InjectableContainer()
        container.store(store)
        let flow = InjectableContainer.withContainer(container) { Flow(screenId: .cooking, recipe: recipe) }
        try prepare(flow).begin()
        #expect(store.cookingProgress == ["toast": 0])
    }
    
    // MARK: Timers
    
    @Test func onlyStepsWithATimeHaveATimer() throws {
        let flow = makeFlow(savedStep: 2)
        let timers = flow.observablePath.viewModelStack.map { ($0 as? StepViewModel)?.timer?.duration }
        #expect(timers == [nil, 120, nil])
    }
    
    @Test func aTimerKeepsItsTimeWhileTheUserIsOnAnotherStep() throws {
        let flow = makeFlow(savedStep: 1)
        try #require(try step(flow).timer).start()
        clock.advance(by: 10)
        
        // Back removes the step's view model; Next makes a new one
        try step(flow).back()
        clock.advance(by: 20)
        try step(flow).next()
        
        let timer = try #require(try step(flow).timer)
        #expect(timer.phase == .running)
        #expect(timer.remaining == 90)
        
        try step(flow).next()
        clock.advance(by: 90)
        try step(flow).back()
        #expect(try step(flow).timer?.phase == .finished)
    }
    
    @Test func timersAreDiscardedWithTheFlow() throws {
        let flow = makeFlow(savedStep: 1)
        try step(flow).timer?.start()
        try step(flow).close()
        #expect(try step(makeFlow(savedStep: 1)).timer?.phase == .ready)
    }
    
    // MARK: Memory
    
    @Test func everythingIsReleasedWhenTheParentDropsTheFlow() throws {
        // The way a parent holds and subscribes to a flow
        var parentViewModel: Flow? = makeFlow(savedStep: 1)
        parentViewModel?.eventSubject.sink { _ in }.store(in: &parentViewModel!.cancellables)
        weak let flow = parentViewModel
        weak let path = flow?.observablePath
        weak let prepareViewModel = flow?.observablePath.rootViewModel as? CookingPrepareViewModel<ScreenId>
        weak let stepViewModel = flow?.observablePath.viewModelStack.last as? StepViewModel
        weak let timer = stepViewModel?.timer
        timer?.start()
        stepViewModel?.showIngredients()
        weak let ingredients = flow?.observablePath.sheetViewModel as? CookingIngredientsViewModel<ScreenId>
        #expect(flow != nil && path != nil && prepareViewModel != nil)
        #expect(stepViewModel != nil && timer?.phase == .running && ingredients != nil)
        
        parentViewModel = nil
        
        #expect(flow == nil)
        #expect(path == nil)
        #expect(prepareViewModel == nil)
        #expect(stepViewModel == nil)
        #expect(timer == nil)
        #expect(ingredients == nil)
    }
}
