//
//  PointsView.swift
//  Project
//
//  Created by Bjoern Kaczmarek on 1/1/2023.
//

import SwiftUI
import Charts
import CoreData

struct PointsView: View {
    static let pointTag: String? = "Points"
    
    @StateObject var viewModel: ViewModel
    var environmentDataController: DataController
    
    let dateOneWeekAgo: Date = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
    let dateTwoWeeksAgo: Date = Calendar.current.date(byAdding: .day, value: -14, to: Date())! // 2 days ago
    
    @State private var showingAlert = false
    @State private var amountSpend = ""
    
    init(dataController: DataController) {
        environmentDataController = dataController
        let viewModel = ViewModel(dataController: dataController)
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        NavigationView {
            List {
                createChart1()
                
                createChart2()
                
                createChart3()
                
                createChart4()
                
                Section {
                    Text("Total points: " + String(viewModel.totalPoints))
                }
                
                Section {
                    Text("Change to last week: " + viewModel.weeklyChangeInPercent )
                }
                
                Section {
                    Text("Average all time: " + String(viewModel.averagePointsPerDay))
                }
                
                Button(action: {
                            showingAlert = true
                        }) {
                            Text("Spend Money")
                                .fontWeight(.bold)
                                .padding()
                                .frame(maxWidth: .infinity) // Makes the button full width
                                .background(Color.red)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                                .padding(.horizontal)
                        }
                        .alert("New Username", isPresented: $showingAlert) {
                            TextField("Enter name here", text: $amountSpend)
                                .textInputAutocapitalization(.words)
                            
                            Button("Spend") {
                                print("Spend: \(amountSpend)")
                                let newPoints = Points(context: environmentDataController.container.viewContext)
                                if let spending = Int16(amountSpend) {
                                    newPoints.amount = (spending * -1)
                                    
                                } else {
                                    newPoints.amount = 0
                                }
                                newPoints.item = "Spending"
                                newPoints.project = ""
                                newPoints.completionDate = Date.now
                                environmentDataController.save()
                            }
                            
                            Button("Cancel") {
                                amountSpend = "" // Optional: Clear input on cancel
                            }
                        }
            }
            .navigationTitle("Points")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink("All points") {
                        AllPointsList()
                    }
                }
            }
        }
    }
    
    func createChart1() -> some View {
        Section {
            Chart {
                ForEach(viewModel.allPoints) { point in
                    if point.amount >= 0 {
                        if point.pointsCompletionDate > dateOneWeekAgo {
                            BarMark(
                                x: .value("Date", point.pointsCompletionDate.formatted(date: .numeric,
                                                                                       time: .omitted)),
                                y: .value("Points", Int(point.amount))
                            )
                            .foregroundStyle(returnChartColor())
                        }
                    }
                }
            }
            .padding(10)
            .frame(height: 200)
        }
    }
    
    func createChart2() -> some View {
        Section {
            Chart {
                ForEach(viewModel.allPoints) { point in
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
    }
    
    func createChart3() -> some View {
        return Section {
            Chart {
                ForEach(viewModel.allPoints) { point in
                    BarMark(
                        x: .value("Projects", point.pointsProject),
                        y: .value("Points", Int(point.amount))
                    )
                    .foregroundStyle(returnChartColor())
                }
            }
            .padding(10)
            .frame(height: 200)
        }
    }
    
    func createChart4() -> some View {
        Section {
            Chart {
                ForEach(viewModel.allPoints) { point in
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
    }
    
    func returnChartColor() -> Color {
        switch viewModel.totalPoints {
        case 180:
            return .red
        default:
            return .blue
        }
    }
    
}

//struct PointsView_Previews: PreviewProvider {
//    static var previews: some View {
//        PointsView()
//    }
//}
