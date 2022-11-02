//
//  ProjectApp.swift
//  Project
//
//  Created by Bjoern Kaczmarek on 31/10/2022.
//

import SwiftUI

@main
struct ProjectApp: App {
    @StateObject var dataController: DataController
    
    init() {
        let dataController = DataController()
        _dataController = StateObject(wrappedValue: dataController)
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, dataController.container.viewContext)
                .environmentObject(dataController)
        }
    }
}
