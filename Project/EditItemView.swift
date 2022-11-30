//
//  EditItemView.swift
//  Project
//
//  Created by Bjoern Kaczmarek on 4/11/2022.
//

import SwiftUI

struct EditItemView: View {
    @AppStorage("score") var score: Int?
    let item: Item
    
    @EnvironmentObject var dataController: DataController
    
    @State private var title: String
    @State private var detail: String
    @State private var priority: Int
    @State private var completed: Bool
    
    @State var newScore = 0
    
    init(item: Item) {
        self.item = item
        
        // State(wrappedValue) creates propertyWrapper, so we can assign itemTitle to title
        _title = State(wrappedValue: item.itemTitle)
        _detail = State(wrappedValue: item.itemDetail)
        _priority = State(wrappedValue: Int(item.priority))
        _completed = State(wrappedValue: item.completed)
    }
    
    var body: some View {
        Form {
            Section(header: Text("Basic settings")) {
                TextField("Item name", text: $title.onChange(update))
                TextField("Description", text: $detail.onChange(update))
            }
            
            Section(header: Text("Priority")) {
                Picker("Priority", selection: $priority.onChange(update)) {
                    Text("Low").tag(1)
                    Text("Medium").tag(2)
                    Text("High").tag(3)
                }
                .pickerStyle(SegmentedPickerStyle())
            }
            
            Section {
                Toggle("Mark Completed", isOn: $completed.onChange(update))
            }
        }
        .navigationTitle("Edit Item")
        .onDisappear(perform: dataController.save)
        .onChange(of: completed) { _  in updateScore() }
    }
    
    func update() {
        //item.project instead of item so completionAmount gets updated as well
        item.project?.objectWillChange.send()
        
        item.title = title
        item.detail = detail
        item.priority = Int16(priority)
        item.completed = completed
    
    }
    
    func updateScore() {
        if completed == true {
            if item.priority == 1 {
                score = Int(score ?? 0) + 10
            } else if item.priority == 2 {
                score = Int(score ?? 0) + 20
            } else if item.priority == 3 {
                score = Int(score ?? 0) + 30
            }
        }
    }
}

struct EditItemView_Previews: PreviewProvider {
    static var previews: some View {
        EditItemView(item: Item.example)
    }
}
