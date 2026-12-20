//
//  UITests.swift
//  BJJDrillSergeant
//
//  Copyright 2026 Tai M. Chan
//  SPDX-License-Identifier: Apache-2.0
//

import XCTest

/// One flow per test (R15.2, and the tab bar of R3.2 and R3.3).
/// The app keeps its data between runs, so tests use unique names and compare before with after.
final class UITests: UITestCase {

    // MARK: - Workouts

    @MainActor
    func testOpenWorkoutAndExercise() throws {
        openTab("workouts")

        // Beginner is selected at first
        XCTAssertTrue(appears(button("workout.mat-basics"), timeout: 10))
        XCTAssertFalse(button("workout.scramble-flow").exists)

        tap("filter.intermediate")
        XCTAssertTrue(appears(button("workout.scramble-flow"), timeout: 10))
        waitForGone(button("workout.mat-basics"))

        tap("workout.scramble-flow")
        XCTAssertTrue(appears(navigationBar("Scramble Flow")))
        XCTAssertTrue(button("star.workout.scramble-flow").exists)
        XCTAssertTrue(button("exercise.7").exists)
        XCTAssertTrue(button("exercise.8").exists)
        XCTAssertTrue(button("exercise.9").exists)
        XCTAssertTrue(button("workout.finish").exists)

        tap("exercise.7")
        XCTAssertTrue(appears(navigationBar("Granby Roll")))
        XCTAssertTrue(button("exercise.video").exists)
        XCTAssertTrue(button("exercise.name").exists)
        XCTAssertTrue(button("star.exercise.7").exists)

        // Back twice: the list keeps the level that was chosen
        goBack()
        XCTAssertTrue(appears(navigationBar("Scramble Flow")))
        goBack()
        XCTAssertTrue(appears(button("workout.scramble-flow"), timeout: 10))
        XCTAssertTrue(button("tab.workouts").exists)
    }

    // MARK: - Log

    @MainActor
    func testFinishedWorkoutAppearsInLog() throws {
        // Show only today, so that a long log does not matter
        openTab("log")
        let today = Calendar.current.component(.day, from: Date())
        let day = button("log.day.\(today)")
        XCTAssertTrue(appears(day, timeout: 10))
        if !day.isSelected {
            tap("log.day.\(today)")
            wait { day.isSelected }
        }
        let before = count(of: "log.entry")

        openTab("workouts")
        tap("workout.mat-basics")
        tap("workout.finish")
        XCTAssertTrue(appears(element("workout.saved"), timeout: 5), "No 'Saved to your log' message")

        openTab("log")
        wait { self.count(of: "log.entry") == before + 1 }
        XCTAssertTrue(day.isSelected)
    }

    // MARK: - Routines

    @MainActor
    func testCreateRoutineAndFindItAfterRelaunch() throws {
        let name = uniqueName("Create")
        openTab("routines")
        tap("routine.create")

        // The flow covers the tab bar (R3.3)
        XCTAssertTrue(appears(button("flow.next"), timeout: 10))
        wait { !self.button("tab.routines").isHittable }
        XCTAssertFalse(button("flow.next").isEnabled, "Next needs one exercise")

        // The order of tapping is the order of the routine
        tap("pick.3")
        tap("pick.1")
        wait { self.button("flow.next").isEnabled }
        tap("flow.next")
        enter(name, into: "flow.name")
        XCTAssertFalse(button("tab.routines").isHittable)

        // Back keeps the picks and the name
        goBack()
        XCTAssertTrue(appears(button("flow.next"), timeout: 10))
        XCTAssertTrue(button("pick.3").isSelected)
        XCTAssertTrue(button("pick.1").isSelected)
        XCTAssertFalse(button("pick.2").isSelected)
        tap("flow.next")
        let field = app.textFields["flow.name"]
        XCTAssertTrue(appears(field, timeout: 10))
        XCTAssertEqual(field.value as? String, name)

        tap("flow.save")
        XCTAssertTrue(appears(button("routine.card.\(name)"), timeout: 10))
        wait { self.button("tab.routines").isHittable }
        XCTAssertEqual(firstRoutineIdentifier(), "routine.card.\(name)")

        // Still there, still first, after the app was closed and opened again
        relaunch()
        openTab("routines")
        XCTAssertTrue(appears(button("routine.card.\(name)"), timeout: 10))
        XCTAssertEqual(firstRoutineIdentifier(), "routine.card.\(name)")

        deleteRoutine(named: name)
    }

    @MainActor
    func testDeleteRoutineAfterConfirming() throws {
        let name = uniqueName("Delete")
        createRoutine(named: name, exercises: [1])

        // Cancelling keeps it
        tap("routine.delete.\(name)")
        let alert = app.alerts.firstMatch
        XCTAssertTrue(appears(alert, timeout: 5))
        alert.buttons["Cancel"].tap()
        waitForGone(alert)
        XCTAssertTrue(button("routine.card.\(name)").exists)

        deleteRoutine(named: name)
        XCTAssertFalse(button("routine.delete.\(name)").exists)
    }

    // MARK: - Search

    @MainActor
    func testSearchAndOpenResults() throws {
        tap("header.search")
        let field = app.textFields["search.field"]
        XCTAssertTrue(appears(field, timeout: 10))
        field.tap()
        dismissKeyboardTip()

        // A part of a word finds an exercise
        field.typeText("shrimp")
        XCTAssertTrue(appears(button("exercise.1"), timeout: 10))
        XCTAssertFalse(button("workout.mat-basics").exists)
        tap("exercise.1")
        XCTAssertTrue(appears(navigationBar("Shrimping (Hip Escape)")))
        XCTAssertTrue(button("exercise.video").exists)
        goBack()

        // Nothing matches
        tap("search.clear")
        field.typeText("zzzqx")
        waitForGone(button("exercise.1"))
        XCTAssertTrue(appears(app.staticTexts["Nothing found. Try other words."]))

        // A workout by its name
        tap("search.clear")
        field.typeText("mat basics")
        XCTAssertTrue(appears(button("workout.mat-basics"), timeout: 10))
        tap("workout.mat-basics")
        XCTAssertTrue(appears(navigationBar("Mat Basics")))
        XCTAssertTrue(button("workout.finish").exists)
    }

    // MARK: - Favorites

    @MainActor
    func testFavoriteIsListedInFavorites() throws {
        openTab("workouts")
        let star = button("star.workout.mat-basics")
        XCTAssertTrue(appears(star, timeout: 10))

        // An earlier run may have left the star on
        if star.value as? String != "Favorite" {
            star.tap()
            wait { star.value as? String == "Favorite" }
        }

        tap("header.profile")
        tap("profile.favorites")
        XCTAssertTrue(appears(button("workout.mat-basics"), timeout: 10))

        // Removing it there changes the star everywhere, and it leaves the list
        tap("star.workout.mat-basics")
        waitForGone(button("workout.mat-basics"))
        goBack()
        goBack()
        XCTAssertTrue(appears(star, timeout: 10))
        XCTAssertEqual(star.value as? String, "Not favorite")
    }

    // MARK: - Profile

    @MainActor
    func testProfileNameIsShownOnHome() throws {
        let name = uniqueName("Hi")
        tap("header.profile")
        tap("profile.edit")
        enter(name, into: "edit.name")
        tap("edit.save")

        // Saving goes back to Profile
        XCTAssertTrue(appears(button("profile.edit"), timeout: 10))
        XCTAssertTrue(app.staticTexts[name].exists)
        goBack()
        XCTAssertTrue(appears(app.staticTexts["Hi, \(name)"]))

        // Without a name, Home shows the app's name again
        tap("header.profile")
        tap("profile.edit")
        enter("", into: "edit.name")
        tap("edit.save")
        XCTAssertTrue(appears(button("profile.edit"), timeout: 10))
        goBack()
        XCTAssertTrue(appears(app.staticTexts["BJJ Drill Sergeant"]))
    }

    // MARK: - Name limit

    /// Typing more than 40 characters leaves the first 40 in the field itself, not only in the model (R8.2, R12.3).
    @MainActor
    func testProfileNameStopsAtFortyCharacters() throws {
        let typed = String(repeating: "abcdefghij", count: 6) + "XY"
        tap("header.profile")
        tap("profile.edit")
        enter(typed, into: "edit.name")
        assertField("edit.name", shows: String(typed.prefix(40)))
        // Nothing is saved: the test leaves with Back
    }

    @MainActor
    func testRoutineNameStopsAtFortyCharacters() throws {
        let typed = String(repeating: "abcdefghij", count: 6) + "XY"
        openTab("routines")
        tap("routine.create")
        tap("pick.1")
        tap("flow.next")
        enter(typed, into: "flow.name")
        assertField("flow.name", shows: String(typed.prefix(40)))
        tap("flow.cancel")
    }

    // MARK: - Tabs

    @MainActor
    func testFourTabsAndTheirScreens() throws {
        let tabs = [
            ("home", "home.banner"),
            ("workouts", "filter.beginner"),
            ("routines", "routine.create"),
            ("log", "log.previous")
        ]
        // The app opens on Home
        XCTAssertTrue(button("tab.home").isSelected)
        XCTAssertEqual(app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'tab.'")).count, 4)

        for (tab, marker) in tabs + [tabs[0]] {
            openTab(tab)
            XCTAssertTrue(appears(button(marker), timeout: 10), "\(tab) shows no \(marker)")
            // Only the tab shown draws its header
            XCTAssertEqual(app.buttons.matching(identifier: "header.search").count, 1)
            for other in tabs.map(\.0) where other != tab {
                XCTAssertFalse(button("tab.\(other)").isSelected)
            }
        }
    }

    @MainActor
    func testTabKeepsItsStack() throws {
        openTab("workouts")
        tap("workout.mat-basics")
        XCTAssertTrue(appears(navigationBar("Mat Basics")))
        // The tab bar stays on pushed screens (R3.3)
        XCTAssertTrue(button("tab.home").isHittable)

        tap("exercise.2")
        XCTAssertTrue(appears(navigationBar("Bridge (Upa)")))

        // Another tab has its own stack ...
        openTab("home")
        XCTAssertTrue(appears(button("home.banner"), timeout: 10))
        XCTAssertFalse(navigationBar("Bridge (Upa)").exists)
        tap("workout.scramble-flow")
        XCTAssertTrue(appears(navigationBar("Scramble Flow")))

        // ... and each tab shows the screen that was left
        openTab("workouts")
        XCTAssertTrue(appears(navigationBar("Bridge (Upa)")))
        openTab("home")
        XCTAssertTrue(appears(navigationBar("Scramble Flow")))
    }

    // MARK: - Helpers

    private func assertField(_ id: String, shows expected: String, file: StaticString = #filePath, line: UInt = #line) {
        let field = app.textFields[id]
        wait(timeout: 5, until: { (field.value as? String)?.count ?? 0 <= expected.count }, file: file, line: line)
        XCTAssertEqual(field.value as? String, expected, file: file, line: line)
    }

    private func firstRoutineIdentifier() -> String {
        app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'routine.card.'")).element(boundBy: 0).identifier
    }
}
