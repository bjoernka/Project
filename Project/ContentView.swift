//
//  ContentView.swift
//  Project
//
//  Created by Bjoern Kaczmarek on 31/10/2022.
//

import SwiftUI
import CoreSpotlight

struct ContentView: View {
    // SceneStorage instead of AppStorage, so selectedView is attached
    // to individual instances of the application (important for iPadOS
    // selectedView is optional, so at the first start it will show HomeView
    @SceneStorage("selectedView") var selectedView: String?
    @EnvironmentObject var dataController: DataController

    private let newProjectActivity = "au.com.bjoernka.project.newProject"

    var body: some View {
        TabView(selection: $selectedView) {
            HomeView(dataController: dataController)
                .tag(HomeView.tag)
                .tabItem {
                    Image(systemName: "house")
                    Text("Home")
                }

            ProjectsView(dataController: dataController, showClosedProjects: false, isTask: false)
                .tag(ProjectsView.openTag)
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text("Projects")
                }

//            ProjectsView(dataController: dataController, showClosedProjects: true)
//                .tag(ProjectsView.closedTag)
//                .tabItem {
//                    Image(systemName: "checkmark")
//                    Text("Closed")
//                }
            ProjectsView(dataController: dataController, showClosedProjects: false, isTask: true)
                .tag(ProjectsView.closedTag)
                .tabItem {
                    Image(systemName: "checkmark")
                    Text("Tasks")
                }

            PointsView(dataController: dataController)
                .tag(PointsView.pointTag)
                .tabItem {
                    Image(systemName: "dollarsign.gauge.chart.lefthalf.righthalf")
                    Text("Points")
                }
        }
        .onContinueUserActivity(CSSearchableItemActionType, perform: moveToHome)
        .onContinueUserActivity(newProjectActivity, perform: createProject)
        .userActivity(newProjectActivity) { activity in
            activity.title = "New Project"
            activity.isEligibleForPrediction = true
        }
        .onOpenURL(perform: openURL)
    }

    func moveToHome(_ input: Any) {
        selectedView = HomeView.tag
    }

    func openURL(_ url: URL) {
        selectedView = ProjectsView.openTag
    }

    func createProject(_ userActivity: NSUserActivity) {
        selectedView = ProjectsView.openTag
    }
}

struct ContentView_Previews: PreviewProvider {
    static var dataController = DataController.preview

    static var previews: some View {
        ContentView()
            .environment(\.managedObjectContext, dataController.container.viewContext)
            .environmentObject(dataController)
    }
}
