//
//  AssetTests.swift
//  ProjectTests
//
//  Created by Bjoern Kaczmarek on 13/12/2022.
//

import XCTest
@testable import Project

class AssetTests: BaseTestCase {

    func testColorsExist() {
        for colour in Project.colors {
            XCTAssertNotNil(UIColor(named: colour), "Failed to load colour '\(colour)' from asset catalog")
        }
    }

    func testJSONLoadsCorrectly() {
        XCTAssertFalse(Award.allAwards.isEmpty, "Failed to load awards from JSON")
    }
}
