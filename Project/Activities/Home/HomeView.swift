//
//  HomeView.swift
//  Project
//
//  Created by Bjoern Kaczmarek on 1/11/2022.
//

import SwiftUI
import CoreSpotlight

struct HomeView: View {
    @AppStorage("score") var score: Int?
    static let tag: String? = "Home"

    @State var selectedItem: Item?

    @StateObject var viewModel: ViewModel

    init(dataController: DataController) {
        let viewModel = ViewModel(dataController: dataController)
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var projectRows: [GridItem] {
        [GridItem(.fixed(100))]
    }

    var scoreToolbarItem: some ToolbarContent {
        ToolbarItem(placement: .navigationBarLeading) {
            Text("\(score ?? 0) points")
                .foregroundColor(.secondary)
                .bold()
        }
    }

    var addDataToolBarItem: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            Button("Add Data", action: viewModel.addSampleData)
        }
    }

    var body: some View {
        NavigationView {
            ScrollView {
                if let item = selectedItem {
                    NavigationLink(destination: EditItemView(item: item),
                                   tag: item,
                                   selection: $selectedItem,
                                   label: EmptyView.init)
                    .id(item)
                }

                VStack(alignment: .leading) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        LazyHGrid(rows: projectRows) {
                            ForEach(viewModel.projects, content: ProjectSummaryView.init)
                        }
                        .padding([.horizontal, .top])
                        .fixedSize(horizontal: false, vertical: true)
                    }
                    VStack(alignment: .leading) {
                        ItemListView(title: "Up next", items: viewModel.upNext)
                        ItemListView(title: "More to explore", items: viewModel.moreToExplore)
                    }
                    .padding(.horizontal)
                }
            }
            .background(Color.systemGroupedBackground.ignoresSafeArea())
            .navigationTitle("Home")
            .toolbar {
                scoreToolbarItem
                addDataToolBarItem
            }
            .onContinueUserActivity(CSSearchableItemActionType, perform: loadSpotlightItem)
        }
    }

    func loadSpotlightItem(_ userActivity: NSUserActivity) {
        if let uniqueIdentifier = userActivity.userInfo?[CSSearchableItemActivityIdentifier] as? String {
            viewModel.selectItem(with: uniqueIdentifier)
        }
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView(dataController: .preview)
    }
}
