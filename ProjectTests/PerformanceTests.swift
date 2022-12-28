//
//  PerformanceTests.swift
//  ProjectTests
//
//  Created by Bjoern Kaczmarek on 26/12/2022.
//

import XCTest
@testable import Project

class PerformanceTests: BaseTestCase {

    func testAwardCalculationPerformance() throws {
        // create a significant amount of test data
        for _ in 1...100 {
            try dataController.createSampleData()
        }

        // simulate lots of awards to check
        let awards = Array(repeating: Award.allAwards, count: 25).joined()
        XCTAssertEqual(awards.count, 500, "This checks the awards count is constant. Change this if you add  awards.")

        measure {
            _ = awards.filter(dataController.hasEarned)
        }
    }

}
