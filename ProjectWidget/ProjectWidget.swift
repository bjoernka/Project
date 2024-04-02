//
//  ProjectWidget.swift
//  ProjectWidget
//
//  Created by Bjoern Kaczmarek on 23/4/2023.
//

import WidgetKit
import SwiftUI
import AppIntents

func setLengthOfArray(array: [Item], length: Int) -> [Item] {
    return array.dropLast(length)
}

struct Provider: TimelineProvider {

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> Void) {
        let entry = SimpleEntry(date: Date(), items: loadItems(), quotes: [Quote.example])
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SimpleEntry>) -> Void) {
        let entry = SimpleEntry(date: Date(), items: loadItems(), quotes: [Quote.example])
        let timeline = Timeline(entries: [entry], policy: .never)
        completion(timeline)
    }

    func placeholder(in context: Context) -> SimpleEntry {
            SimpleEntry(date: Date(), items: loadItems(), quotes: [Quote.example])
    }

    func loadItems() -> [Item] {
        let dataController = DataController()
        let itemRequest = dataController.fetchRequestForTopItems(count: 3)
        print(dataController.results(for: itemRequest))
        return dataController.results(for: itemRequest)
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let items: [Item]
    let quotes: [Quote]?
}

struct QuoteEntry: TimelineEntry {
    let date: Date
    let quote: [Quote]
}

struct ProjectWidgetEntryView: View {
    var entry: Provider.Entry

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("Tasks")
                    .foregroundStyle(.blue)
                    //.font(.title2)
                    .bold()
                ForEach(entry.items) { item in
                    HStack {
                        if #available(iOSApplicationExtension 17.0, *) {
                            Button {
                                print("AppIntent")
                            } label: {
                                Image(systemName: "circle")
                            }

                        } else {
                            Image(systemName: "circle")
                        }
                        Text("\(item.itemTitle)")
                            .lineLimit(1)
                            .allowsTightening(true)
                            .scaledToFill()
                            .font(.footnote)
                    }
                    Spacer(minLength: 4)
                }
                Spacer()
            }
            Spacer()
        }
        .widgetBackground(Color.white)
    }
}

struct ProjectWidgetMultipleEntryView: View {
    var entry: Provider.Entry

    var body: some View {
        VStack {
            Text("\(entry.quotes![0].quote)")
        }
        .widgetBackground(Color.white)
    }
}

@main
struct ProjectWidgets: WidgetBundle {
    var body: some Widget {
        SimpleProjectWidget()
        ComplexProjectWidget()
    }
}

struct SimpleProjectWidget: Widget {
    let kind: String = "ProjectWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            ProjectWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Up next")
        .description("Your #1 top-priority item.")
        .supportedFamilies([.systemSmall])
    }
}

struct ComplexProjectWidget: Widget {
    let kind: String = "ComplexProjectWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            ProjectWidgetMultipleEntryView(entry: entry)
        }
        .configurationDisplayName("Up next")
        .description("Your most important items.")
        .supportedFamilies([.systemMedium])
    }
}

struct ProjectWidget_Previews: PreviewProvider {
    static var previews: some View {
        ProjectWidgetEntryView(entry: SimpleEntry(date: Date(), items: 
            [Item.example, Item.example, Item.example], quotes: nil))
            .previewContext(WidgetPreviewContext(family: .systemSmall))
    }
}

struct MultiProjectWidget_Previews: PreviewProvider {
    static var previews: some View {
        ProjectWidgetMultipleEntryView(entry: SimpleEntry(date: Date(), items: [Item.example], quotes: [Quote.example]))
            .previewContext(WidgetPreviewContext(family: .systemSmall))
    }
}

extension View {
    func widgetBackground(_ backgroundView: some View) -> some View {
        if #available(iOSApplicationExtension 17.0, *) {
            return containerBackground(for: .widget) {
                backgroundView
            }
        } else {
            return background(backgroundView)
        }
    }
}

