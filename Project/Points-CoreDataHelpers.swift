//
//  Points-CoreDataHelpers.swift
//  Project
//
//  Created by Bjoern Kaczmarek on 1/1/2023.
//

import Foundation
import SwiftUI
import CoreData

extension Points {

    var pointsItem: String {
        item ?? ""
    }

    var pointsProject: String {
        project ?? ""
    }

    var pointsCompletionDate: Date {
        completionDate ?? Date()
    }

    static var example: Points {
        let controller = DataController.preview
        let viewContext = controller.container.viewContext

        let point = Points(context: viewContext)
        point.item = "Example Item"
        point.project = "Example Project"
        point.amount = 3
        point.completionDate = Date()

        return point
    }

}
