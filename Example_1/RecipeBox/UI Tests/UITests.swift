//
//  UITests.swift
//  RecipeBox
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import XCTest

final class UITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
        // The launch tests rotate the simulator and it stays rotated, so always start upright.
        XCUIDevice.shared.orientation = .portrait
    }

    @MainActor
    func testHomeShows() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.navigationBars["Recipes"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testCookingInSheet() throws {
        try runCookingFlow(style: "Sheet")
    }

    @MainActor
    func testCookingFullScreen() throws {
        try runCookingFlow(style: "Full screen")
    }

    @MainActor
    func testCookingOverlay() throws {
        try runCookingFlow(style: "Overlay")
    }

    @MainActor
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }

    // MARK: - Helpers

    /// Opens Scrambled eggs, starts cooking in the given style, goes to step 1, closes and checks for Resume cooking.
    @MainActor
    private func runCookingFlow(style: String) throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.navigationBars["Recipes"].waitForExistence(timeout: 5))
        let menu = app.buttons["cooking-presentation-menu"]
        XCTAssertTrue(menu.waitForExistence(timeout: 5))
        // Home's toolbar button gives the screen-edge inset to compare the close button with, whatever the device.
        let windowFrame = app.windows.firstMatch.frame
        let edgeInset = windowFrame.maxX - menu.frame.maxX
        menu.tap()
        let styleItem = app.buttons[style]
        XCTAssertTrue(styleItem.waitForExistence(timeout: 5))
        styleItem.tap()

        let row = app.buttons["recipe-row-scrambled-eggs"]
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        row.tap()

        let cookingButton = app.buttons["cooking-button"]
        XCTAssertTrue(cookingButton.waitForExistence(timeout: 5))
        XCTAssertEqual(cookingButton.label, "Start cooking")
        cookingButton.tap()

        let begin = app.buttons["begin-button"]
        XCTAssertTrue(begin.waitForExistence(timeout: 5))
        begin.tap()
        XCTAssertTrue(app.staticTexts["step-progress-label"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["step-progress-label"].label, "Step 1 of 5")

        let close = app.buttons["close-cooking-button"]
        XCTAssertTrue(close.waitForExistence(timeout: 5))
        // Only the overlay is a card with a 20 pt margin, so its close button sits about 20 pt further in
        // than Home's toolbar button. Half of that margin separates the styles on any device.
        let extraInset = (windowFrame.maxX - close.frame.maxX) - edgeInset
        if style == "Overlay" {
            XCTAssertGreaterThan(extraInset, 10, "Overlay close button should sit inside a card margin")
            assertOverlayBlocksTouches(app: app)
        } else {
            XCTAssertLessThan(extraInset, 10, "\(style) close button should be at the screen's toolbar edge")
            XCTAssertFalse(cookingButton.isHittable, "Detail screen should be covered by \(style)")
        }
        close.tap()

        // The overlay leaves Home and the detail screen visible to XCUITest, so wait for the flow to go.
        expectNotExists(app.staticTexts["step-progress-label"])
        expectNotExists(close)
        let resume = app.buttons["cooking-button"]
        XCTAssertTrue(resume.waitForExistence(timeout: 5))
        let resumeShown = NSPredicate(format: "label == 'Resume cooking' AND isHittable == true")
        expectation(for: resumeShown, evaluatedWith: resume)
        waitForExpectations(timeout: 5)
    }

    /// The overlay must block touches outside its card. XCUITest still reports the screens behind the dimmed
    /// background as hittable, so tap the detail screen's Back button where it shows above the card. If the
    /// tap got through, the detail screen would pop and the Resume check after Close would fail.
    @MainActor
    private func assertOverlayBlocksTouches(app: XCUIApplication) {
        // Two navigation bars are on screen: the detail screen's, behind, and the flow's, inside the card.
        let bars = app.navigationBars.allElementsBoundByIndex.sorted { $0.frame.minY < $1.frame.minY }
        XCTAssertEqual(bars.count, 2, "Expected the detail screen's and the flow's navigation bars")
        guard let detailBar = bars.first, let cardBar = bars.last, detailBar != cardBar else { return }
        let back = detailBar.buttons["BackButton"].frame
        // The card, and with it the flow's bar, starts below the detail bar's top, so the part of the Back
        // button above the flow's bar is outside the card.
        let cardTop = cardBar.frame.minY
        let point = CGPoint(x: back.midX, y: (back.minY + min(back.maxY, cardTop)) / 2)
        XCTAssertTrue(back.contains(point), "Tap point must be over the detail screen's Back button")
        XCTAssertLessThan(point.y, cardTop, "Tap point must be above the card")
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: point.x, dy: point.y)).tap()
        XCTAssertEqual(app.staticTexts["step-progress-label"].label, "Step 1 of 5")
    }

    @MainActor
    private func expectNotExists(_ element: XCUIElement) {
        expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: element)
        waitForExpectations(timeout: 5)
    }
}
