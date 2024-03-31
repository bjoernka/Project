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

    var totalPoints: Int = 0

    init() {
        points = FetchRequest<Points>(entity: Points.entity(),
        sortDescriptors: [
            NSSortDescriptor(keyPath: \Points.item, ascending: false)
        ])
    }

    func createChart() -> some View {
        return Section {
            Chart {
                ForEach(points.wrappedValue) { point in
                    BarMark(
                        x: .value("Projects", point.project!),
                        y: .value("Points", Int(point.amount))
                    )
                    .foregroundStyle(returnChartColor())
                }
            }
            .padding(10)
            .frame(height: 200)
        }
    }

    var body: some View {
        NavigationView {
            List {
                Section {
                    Chart {
                        ForEach(points.wrappedValue) { point in
                            if point.pointsCompletionDate > Calendar.current.date(byAdding: .day,
                                                                                  value: -7,
                                                                                  to: Date())! {
                                BarMark(
                                    x: .value("Date", point.pointsCompletionDate.formatted(date: .numeric,
                                                                                           time: .omitted)),
                                    y: .value("Points", Int(point.amount))
                                )
                                .foregroundStyle(returnChartColor())
                            }
                        }
                    }
                    .padding(10)
                    .frame(height: 200)
                }

                Section {
                    Chart {
                        ForEach(points.wrappedValue) { point in
                            BarMark(
                                x: .value("Date",
                                          Calendar(identifier: .gregorian).component(.weekOfYear,
                                                                                     from: point.pointsCompletionDate)),
                                y: .value("Points", Int(point.amount))
                            )
                            .foregroundStyle(returnChartColor())
                        }
                    }
                    .padding(10)
                    .frame(height: 200)
                }

                createChart()

                Section {
                    Chart {
                        ForEach(points.wrappedValue) { point in
                            if point.pointsProject == "Evening" || point.pointsProject == "Morning" {
                                BarMark(
                                    x: .value("Points", Int(point.amount)),
                                    y: .value("Date", point.pointsItem)
                                )
                                .foregroundStyle(returnChartColor())
                            }
                        }
                    }
                    .padding(10)
                    .frame(height: 400)
                }

                Section {
                    Text("Total points: " + String(calculateAllPoints()))
                }

                Section {
                    Text("Change to last week:")
                }

                Section {
                    Text("Average all time:")
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink("All points") {
                        AllPointsList()
                    }
                }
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

    func calculateAllPoints() -> Int {
        var totalPoints: Int = 0
        for point in points.wrappedValue {
            totalPoints += Int(point.amount)
        }
        return totalPoints
    }

    func returnChartColor() -> Color {
        switch calculateAllPoints() {
        case 180:
            return .red
        default:
            return .blue
        }

    }
}

struct PointsView_Previews: PreviewProvider {
    static var previews: some View {
        PointsView()
    }
}
