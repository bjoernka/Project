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

    @State private var remindMe: Bool
    @State private var reminderTime: Date
    @State private var showingNotificationsError = false

    @State var newScore = 0

    init(item: Item) {
        self.item = item

        // State(wrappedValue) creates propertyWrapper, so we can assign itemTitle to title
        _title = State(wrappedValue: item.itemTitle)
        _detail = State(wrappedValue: item.itemDetail)
        _priority = State(wrappedValue: Int(item.priority))
        _completed = State(wrappedValue: item.completed)

        if let itemReminderTime = item.reminderTime {
            _reminderTime = State(wrappedValue: itemReminderTime)
            _remindMe = State(wrappedValue: true)
        } else {
            _reminderTime = State(wrappedValue: Date())
            _remindMe = State(wrappedValue: false)
        }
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

            Section(header: Text("Project reminders")) {
                Toggle("Show reminders", isOn: $remindMe.animation().onChange(update))
                    .alert(isPresented: $showingNotificationsError) {
                        Alert(title: Text("Oops!"),
                              message: Text("There was a problem. Please check you have notifications enabled."),
                              primaryButton: .default(Text("Check Settings"), action: showAppSettings),
                              secondaryButton: .cancel()
                        )
                    }

                if remindMe {
                    DatePicker("Reminder time",
                               selection: $reminderTime.onChange(update),
                               displayedComponents: .hourAndMinute)
                }
            }

            Section {
                Toggle("Mark Completed", isOn: $completed.onChange(update))
            }
        }
        .navigationTitle("Edit Item")
        .onDisappear(perform: save)
        .onChange(of: completed) { _  in updateScore() }
    }

    func update() {
        // item.project instead of item so completionAmount gets updated as well
        item.project?.objectWillChange.send()

        item.title = title
        item.detail = detail
        item.priority = Int16(priority)
        item.completed = completed

        if remindMe {
            item.reminderTime = reminderTime

            dataController.addReminders(for: item) { success in
                if success == false {
                    item.reminderTime = nil
                    remindMe = false
                    showingNotificationsError = true
                }
            }
        } else {
            item.reminderTime = nil
            dataController.removeReminders(for: item)
        }

    }

    func save() {
        dataController.update(item)
    }

    func updateScore() {

        score = 0

        if completed == true {
            if item.priority == 1 {
                score = 10
            } else if item.priority == 2 {
                score = 20
            } else if item.priority == 3 {
                score = 30
            }
        }

        let newPoints = Points(context: dataController.container.viewContext)
        newPoints.amount = Int16(score!)
        newPoints.item = item.itemTitle
        newPoints.project = item.project?.projectTitle
        newPoints.completionDate = Date.now
        dataController.save()

    }

    func showAppSettings() {
        guard let settingsURL = URL(string: UIApplication.openSettingsURLString) else {
            return
        }

        if UIApplication.shared.canOpenURL(settingsURL) {
            UIApplication.shared.open(settingsURL)
        }

    }
}

struct EditItemView_Previews: PreviewProvider {
    static var previews: some View {
        EditItemView(item: Item.example)
    }
}
