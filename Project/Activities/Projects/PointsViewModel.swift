//
//  ViewModel.swift
//  Project
//
//  Created by Bjorn Kaczmarek on 2/10/2025.
//
import CoreData
import Foundation
import SwiftUI

extension PointsView {
    class ViewModel: NSObject, ObservableObject, NSFetchedResultsControllerDelegate {
        var dataController: DataController
        @Published var allPoints = [Points]()
        @Published var totalPoints: Int = 0
        @Published var currentWeeksPoints: Int = 0
        @Published var lastWeeksPoints: Int = 0
        @Published var averagePointsPerDay: Int = 0
        @Published var weeklyChangeInPercent: String = ""
        private let points: NSFetchRequest<Points>
        
        let dateOneWeekAgo: Date = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
        let dateTwoWeeksAgo: Date = Calendar.current.date(byAdding: .day, value: -14, to: Date())! // 2 days ago
        
        init(dataController: DataController) {
            self.dataController = dataController
            points = Points.fetchRequest()
            //points.predicate = NSPredicate(format: "closed = false")
            points.sortDescriptors = [NSSortDescriptor(keyPath: \Points.item, ascending: true)]
            
            let pointsFetchController = NSFetchedResultsController(fetchRequest: points,
                                                                   managedObjectContext: dataController.container.viewContext,
                                                                   sectionNameKeyPath: nil,
                                                                   cacheName: nil)
            super.init()
            pointsFetchController.delegate = self
            
            do {
                try pointsFetchController.performFetch()
                allPoints = pointsFetchController.fetchedObjects ?? []
            } catch {
                print("Error trying to fetch points : \(error)")
            }
            
            getAveragePointsPerDay()
            calculateWeeklyChange()
        }
        
        
        
        func calculateAllPoints() -> Int {
            for point in allPoints {
                totalPoints += Int(point.amount)
            }
            return totalPoints
        }
        
        func getAveragePointsPerDay() {
            let urlToDocumentsFolder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).last!
            //installDate is NSDate of install
            let installDate = (try! FileManager.default.attributesOfItem(atPath: urlToDocumentsFolder.path)[FileAttributeKey.creationDate])
            print("This app was installed by the user on " + (String(describing: installDate)))
            
            let calendar = Calendar.current
            let currentDate = Date()
            let components = calendar.dateComponents([.day], from: installDate as! Date, to: currentDate)
            
            if let componentsDay = components.day {
                if let daysSinceInstallation = Int(String(describing: componentsDay)) {
                    if daysSinceInstallation != 0 {
                        averagePointsPerDay = (calculateAllPoints() / daysSinceInstallation)
                    }
                } else {
                    averagePointsPerDay = 0
                }
            } else {
                averagePointsPerDay = 0
            }
        }
        
        func calculateWeeklyChange() {
            
            for point in allPoints {
                if point.pointsCompletionDate > dateOneWeekAgo {
                    currentWeeksPoints += Int(point.amount)
                }
                if point.pointsCompletionDate > dateTwoWeeksAgo && point.pointsCompletionDate < dateOneWeekAgo {
                    lastWeeksPoints += Int(point.amount)
                }
            }
            
            weeklyChangeInPercent = (calculatePercentage(part: currentWeeksPoints, total: lastWeeksPoints) + "%")
        }
        
        func calculatePercentage(part: Int, total: Int) -> String {
            // Check to prevent division by zero
            guard total != 0 else { return "0.0" }

            // Cast the integers to Double before dividing to ensure floating-point math,
            // then multiply by 100 to get the percentage value.
            let doublePercentage = (Double(part) / Double(total)) * 100
            return String(format: "%.2f", doublePercentage)
        }
        
    }
}
