//
//  AllPointsList.swift
//  Project
//
//  Created by Bjoern Kaczmarek on 25/6/2023.
//

import SwiftUI
import CoreData

struct AllPointsList: View {

    let points: FetchRequest<Points>

    @EnvironmentObject var dataController: DataController

    init() {
        points = FetchRequest<Points>(entity: Points.entity(),
        sortDescriptors: [
            NSSortDescriptor(keyPath: \Points.item, ascending: false)
        ])
    }

    var body: some View {
        List {
            ForEach(points.wrappedValue) { point in
                HStack {
                    Text(point.pointsItem)
                    Text("\(point.amount)")
                    Text("\(point.pointsCompletionDate)")
                }
            }
            .onDelete { offsets in
                for offset in offsets {
                    dataController.delete(points.wrappedValue[offset])
                    dataController.save()
                }
            }
        }
    }
}

struct AllPointsList_Previews: PreviewProvider {
    static var previews: some View {
        AllPointsList()
    }
}
