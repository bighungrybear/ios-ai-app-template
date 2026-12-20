//
//  UITestSupport.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import XCTest

/// Steps that the UI tests share. Every test starts a fresh launch in portrait, and finds
/// controls by accessibility identifier. Nothing here needs the internet or earlier runs.
class UITestCase: XCTestCase {

    /// The one-time tip that a new simulator shows over the keyboard
    private static var keyboardTipChecked = false

    let app = XCUIApplication()

    override func setUpWithError() throws {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
        launch()
    }

    // MARK: - Launching

    func launch() {
        app.launch()
        XCTAssertTrue(appears(app.buttons["tab.home"], timeout: 20), "The app did not open")
    }

    func relaunch() {
        app.terminate()
        launch()
    }

    // MARK: - Finding

    func button(_ id: String) -> XCUIElement {
        app.buttons[id]
    }

    /// Any kind of element: rows and messages are not always buttons
    func element(_ id: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    func count(of id: String) -> Int {
        app.descendants(matching: .any).matching(identifier: id).count
    }

    func navigationBar(_ title: String) -> XCUIElement {
        app.navigationBars[title]
    }

    // MARK: - Acting

    /// Waits for the control, scrolls it into view if it is below (or above) the fold, and taps it.
    func tap(_ id: String, scrolling direction: ScrollDirection = .down, file: StaticString = #filePath, line: UInt = #line) {
        let control = button(id)
        XCTAssertTrue(appears(control, timeout: 10), "\(id) is not there", file: file, line: line)
        reveal(control, direction: direction)
        control.tap()
    }

    enum ScrollDirection {
        case down, up
    }

    /// Swipes the screen until the control can be tapped
    func reveal(_ control: XCUIElement, direction: ScrollDirection = .down) {
        var swipes = 0
        while !control.isHittable && swipes < 12 {
            if direction == .down {
                app.swipeUp()
            } else {
                app.swipeDown()
            }
            swipes += 1
        }
        XCTAssertTrue(control.isHittable, "\(control) cannot be reached")
    }

    /// The leading button of the navigation bar: Back
    func goBack(file: StaticString = #filePath, line: UInt = #line) {
        let back = app.navigationBars.buttons.element(boundBy: 0)
        XCTAssertTrue(appears(back, timeout: 5), "No back button", file: file, line: line)
        back.tap()
    }

    /// Replaces what is in a text field.
    func enter(_ text: String, into id: String, file: StaticString = #filePath, line: UInt = #line) {
        let field = app.textFields[id]
        XCTAssertTrue(appears(field, timeout: 10), "\(id) is not there", file: file, line: line)
        reveal(field)
        field.tap()
        dismissKeyboardTip()
        if let current = field.value as? String, !current.isEmpty, current != field.placeholderValue {
            field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: current.count))
        }
        if !text.isEmpty {
            field.typeText(text)
        }
    }

    /// A new simulator shows a tip over the keyboard the first time: "Continue" closes it.
    func dismissKeyboardTip() {
        guard !Self.keyboardTipChecked else { return }
        Self.keyboardTipChecked = true
        let proceed = app.buttons["Continue"]
        if proceed.waitForExistence(timeout: 3) {
            proceed.tap()
        }
    }

    // MARK: - Waiting

    /// True once the element exists. A query that already succeeds costs no waiting.
    func appears(_ control: XCUIElement, timeout: TimeInterval = 10) -> Bool {
        control.exists || control.waitForExistence(timeout: timeout)
    }

    /// Waits until a condition is true, polling like XCTest does for queries
    func wait(timeout: TimeInterval = 10, until condition: @escaping () -> Bool, file: StaticString = #filePath, line: UInt = #line) {
        let expectation = XCTNSPredicateExpectation(
            predicate: NSPredicate { _, _ in condition() }, object: nil
        )
        let result = XCTWaiter().wait(for: [expectation], timeout: timeout)
        XCTAssertEqual(result, .completed, "The condition did not become true", file: file, line: line)
    }

    func waitForGone(_ control: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(control.exists == false || control.waitForNonExistence(timeout: 10), "\(control) is still there", file: file, line: line)
    }

    // MARK: - Shared flows

    /// A name that no earlier run used
    func uniqueName(_ prefix: String) -> String {
        prefix + String(Int(Date().timeIntervalSince1970 * 1000) % 1_000_000_000)
    }

    func openTab(_ tab: String) {
        tap("tab.\(tab)")
        wait { self.button("tab.\(tab)").isSelected }
    }

    /// Makes a routine from the exercises, in the order given, and returns when the list shows again.
    func createRoutine(named name: String, exercises: [Int]) {
        openTab("routines")
        tap("routine.create")
        for number in exercises {
            tap("pick.\(number)")
        }
        tap("flow.next")
        enter(name, into: "flow.name")
        tap("flow.save")
        XCTAssertTrue(appears(button("routine.card.\(name)"), timeout: 10), "The routine was not saved")
    }

    /// Deletes a routine from the Routines tab, through the confirmation
    func deleteRoutine(named name: String) {
        openTab("routines")
        tap("routine.delete.\(name)")
        let alert = app.alerts.firstMatch
        XCTAssertTrue(appears(alert, timeout: 5))
        alert.buttons["Delete"].tap()
        waitForGone(button("routine.card.\(name)"))
    }
}
