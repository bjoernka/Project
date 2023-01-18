//
//  PointsView.swift
//  Project
//
//  Created by Bjoern Kaczmarek on 1/1/2023.
//

import SwiftUI
import Charts

struct PointsView: View {
    static let pointTag: String? = "Points"

    @EnvironmentObject var dataController: DataController
    @Environment(\.managedObjectContext) var managedObjectContext

    let points: FetchRequest<Points>

    init() {
        points = FetchRequest<Points>(entity: Points.entity(),
        sortDescriptors: [
            NSSortDescriptor(keyPath: \Points.item, ascending: false)
        ])
    }

    var body: some View {
        List {
            Section {
                Chart {
                    ForEach(points.wrappedValue) { point in
                        BarMark(
                            x: .value("Date", point.pointsCompletionDate.formatted(date: .numeric, time: .omitted)),
                            y: .value("Points", Int(point.amount))
                        )
                    }
                }
                .padding(10)
                .frame(height: 400)
            }

            Section {
                Text("Average this week:")
            }

            Section {
                Text("Change to last week:")
            }

            Section {
                Text("Average all time:")
            }
        }
//        List {
//            ForEach(points.wrappedValue) { point in
//                Section {
//                    Text("\(point.amount)")
//                    Text(point.pointsItem)
//                    Text(point.pointsProject)
//                    Text("\(point.pointsCompletionDate.formatted())")
//                }
//            }
//        }
    }
}

struct PointsView_Previews: PreviewProvider {
    static var previews: some View {
        PointsView()
    }
}
