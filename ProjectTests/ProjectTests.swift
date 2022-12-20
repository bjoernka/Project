//
//  ProjectTests.swift
//  ProjectTests
//
//  Created by Bjoern Kaczmarek on 13/12/2022.
//

import CoreData
import XCTest
@testable import Project

class BaseTestCase: XCTestCase {

    var dataController: DataController!
    var managedObjectContext: NSManagedObjectContext!

    override func setUpWithError() throws {
        dataController = DataController(inMemory: true)
        managedObjectContext = dataController.container.viewContext
    }
}
