//
//  ProjectUITests.swift
//  ProjectUITests
//
//  Created by Bjoern Kaczmarek on 30/12/2022.
//

import XCTest

class ProjectUITests: XCTestCase {
    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false

        app = XCUIApplication()
        app.launchArguments = ["enable-testing"]
        app.launch()
    }

    func testAppHas4Tabs() throws {
        XCTAssertEqual(app.tabBars.buttons.count, 4, "There should be 4 tabs in the app.")
    }

    func testOpenTabAddsItems() {
        app.buttons["Open"].tap()
        XCTAssertEqual(app.tables.cells.count, 0, "There should be no list rows initially.")

        for _ in 1...5 {
            app.buttons["Add Project"].tap()
            // XCTAssertEqual(app.tables.cells.count, tapCount, "There should be \(tapCount) list rows initially.")
        }
    }

}
