//
//  ContentView.swift
//  Project
//
//  Created by Bjoern Kaczmarek on 31/10/2022.
//

import SwiftUI

struct ContentView: View {
    // SceneStorage instead of AppStorage, so selectedView is attached
    // to individual instances of the application (important for iPadOS
    // selectedView is optional, so at the first start it will show HomeView
    @SceneStorage("selectedView") var selectedView: String?

    var body: some View {
        TabView(selection: $selectedView) {
            HomeView()
                .tag(HomeView.tag)
                .tabItem {
                    Image(systemName: "house")
                    Text("Home")
                }

            ProjectsView(showClosedProjects: false)
                .tag(ProjectsView.openTag)
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text("Open")
                }

            TaskView()
                .tag(TaskView.taskTag)
                .tabItem {
                    Image(systemName: "checkmark")
                    Text("Tasks")
                }

            PointsView()
                .tabItem {
                    Image(systemName: "chart.bar")
                    Text("Points")
                }

//            AwardsView()
//                .tag(AwardsView.tag)
//                .tabItem {
//                    Image(systemName: "rosette")
//                    Text("Awards")
//                }

        }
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
