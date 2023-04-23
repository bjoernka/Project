//
//  ProjectsViewModel.swift
//  Project
//
//  Created by Bjoern Kaczmarek on 21/1/2023.
//

import CoreData
import Foundation
import SwiftUI

extension ProjectsView {
    class ViewModel: NSObject, ObservableObject, NSFetchedResultsControllerDelegate {
        let dataController: DataController

        var sortOrder = Item.SortOrder.optimised

        let showClosedProjects: Bool

        let isTask: Bool

        private let projectsController: NSFetchedResultsController<Project>
        @Published var projects = [Project]()

        @Published var showingUnlockView = false

        init(dataController: DataController, showClosedProjects: Bool, isTask: Bool) {
            self.showClosedProjects = showClosedProjects
            self.dataController = dataController
            self.isTask = isTask

            let request: NSFetchRequest<Project> = Project.fetchRequest()
            request.sortDescriptors = [NSSortDescriptor(keyPath: \Project.creationDate, ascending: false)]
            request.predicate = NSPredicate(format: "isTask = %d", isTask)

            projectsController = NSFetchedResultsController(fetchRequest: request,
                                                            managedObjectContext: dataController.container.viewContext,
                                                            sectionNameKeyPath: nil,
                                                            cacheName: nil)

            super.init()
            projectsController.delegate = self

            do {
                try projectsController.performFetch()
                projects = projectsController.fetchedObjects ?? []
            } catch {
                print("Failed to fetch our projects.")
            }
        }

        func addProject() {
            // let canCreate = dataController.fullVersionUnlocked ||
            // dataController.count(for: Project.fetchRequest()) < 3
            let canCreate = true

            if canCreate {
                let project = Project(context: dataController.container.viewContext)
                project.closed = false
                project.creationDate = Date()
                project.isTask = isTask
                dataController.save()
            } else {
                // showingUnlockView.toggle()
            }
        }

        func addItem(to project: Project) {
            let item = Item(context: dataController.container.viewContext)
            item.project = project
            item.creationDate = Date()
            dataController.save()
        }

        func delete(_ offsets: IndexSet, from project: Project) {
            // call before loop, so methods in projectItems don't get executed every time
            let allItems = project.projectItems(using: sortOrder)

            for offset in offsets {
                let item = allItems[offset]
                dataController.delete(item)
            }

            // items get deleted in batches, if it needs to be deleted immediately call:
            // dataController.container.viewContext.processPendingChanges()

            dataController.save()
        }

        func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
            if let newProjects = controller.fetchedObjects as? [Project] {
                projects = newProjects
            }
        }

        func untickAll() {
            for project in projects {
                for item in project.projectItems {
                    item.completed = false
                }
                project.title = project.projectTitle
            }
            dataController.save()
        }
    }
}
