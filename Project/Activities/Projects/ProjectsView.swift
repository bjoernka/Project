//
//  ProjectsView.swift
//  Project
//
//  Created by Bjoern Kaczmarek on 1/11/2022.
//

import SwiftUI

struct ProjectsView: View {
    // Optional strings so AppStorage value and tag value are the same type
    static let openTag: String? = "Open"
    static let closedTag: String? = "Closed"

    @StateObject var viewModel: ViewModel

    @State private var showingSortOrder = false

    init(dataController: DataController, showClosedProjects: Bool, isTask: Bool) {
        let viewModel = ViewModel(dataController: dataController,
                                  showClosedProjects: showClosedProjects,
                                  isTask: isTask)
        _viewModel = StateObject(wrappedValue: viewModel)

        // dataController.appLaunched()
    }

    var projectsList: some View {
        List {
            ForEach(viewModel.projects) { project in
                Section(header: ProjectHeaderView(project: project)) {
                    ForEach(project.projectItems(using: viewModel.sortOrder)) { item in
                        ItemRowView(project: project, item: item)
                    }
                    // offsets is index-set (already sorted, with unique integers), not an array
                    .onDelete { offsets in
                        viewModel.delete(offsets, from: project)
                    }

                    if viewModel.showClosedProjects == false {
                        Button {
                            withAnimation {
                                viewModel.addItem(to: project)
                            }
                        } label: {
                            Label("Add New Item", systemImage: "plus")
                        }
                    }
                }
            }
        }
        .listStyle(InsetGroupedListStyle())
    }

    var untickAllToolbarItem: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            Button {
                withAnimation {
                    viewModel.untickAll()
                }
            } label: {
                Label("Untick all", systemImage: "minus")
            }
        }
    }

    var addProjectToolbarItem: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            // don't add new closed projects
            if viewModel.showClosedProjects == false {
                // no toolbarButton necessary, let system decide depending on platform (iOS, macOS, tvOS)
                Button {
                    withAnimation {
                        viewModel.addProject()
                    }
                } label: {
                    // In iOS 14.3 VoiceOver has a glitch that reads the label
                    // "Add Project" as "Add" no matter what accessibility label
                    // we give this toolbar button when using a Label.
                    // As a result, when VoiceOver is running, we use a text view for
                    // the button instead, forcing a correct reading without losing
                    // the original layout.
                    if UIAccessibility.isVoiceOverRunning {
                        Text("Add Project")
                    } else {
                        Label("Add Project", systemImage: "plus")
                    }
                }
            }
        }
    }

    var sortOrderToolbarItem: some ToolbarContent {
        ToolbarItem(placement: .navigationBarLeading) {
            Button {
                showingSortOrder.toggle()
            } label: {
                Label("Sort", systemImage: "arrow.up.arrow.down")
            }
        }
    }

    var body: some View {
        NavigationView {
            Group {
                if viewModel.projects.isEmpty {
                    Text("There is nothing here right now.")
                        .foregroundColor(.secondary)
                } else {
                    projectsList
                }
            }
            .navigationTitle(viewModel.isTask ? "Tasks" : "Open Projects")
            .toolbar {
                untickAllToolbarItem
                addProjectToolbarItem
                sortOrderToolbarItem
            }

            .confirmationDialog("Sort Items", isPresented: $showingSortOrder, titleVisibility: .visible) {
                Button("Optimised") { viewModel.sortOrder = .optimised}
                Button("Creation Date") { viewModel.sortOrder = .creationDate}
                Button("Title") { viewModel.sortOrder  = .title}
            }

            SelectSomethingView()
        }
        .sheet(isPresented: $viewModel.showingUnlockView) {
            UnlockView()
        }
        .onOpenURL(perform: openURL)
    }

    func openURL(_ url: URL) {
        viewModel.addProject()
    }
}

struct ProjectsView_Previews: PreviewProvider {
    static var dataController = DataController.preview

    static var previews: some View {
        ProjectsView(dataController: DataController.preview, showClosedProjects: false, isTask: false)
    }
}
