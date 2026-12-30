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
        let entry = SimpleEntry(date: Date(), items: loadItems(), quotes: Quote.allQuotes, points: getPoints())
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SimpleEntry>) -> Void) {
        let entry = SimpleEntry(date: Date(), items: loadItems(), quotes: Quote.allQuotes, points: getPoints())
        let timeline = Timeline(entries: [entry], policy: .never)
        completion(timeline)
    }

    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), items: loadItems(), quotes: Quote.allQuotes, points: getPoints())
    }

    func loadItems() -> [Item] {
        let dataController = DataController()
        let itemRequest = dataController.fetchRequestForTopItems(count: 3)
        print(dataController.results(for: itemRequest))

        return dataController.results(for: itemRequest)
    }

    func getPoints() -> [Points] {
        let dataController = DataController()
        let pointRequest = dataController.fetchRequestForPoints()
        return dataController.results(for: pointRequest)
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let items: [Item]
    let quotes: [Quote]?
    let points: [Points]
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
                    // .font(.title2)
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
    @State var quoteNumber: Int = Int.random(in: 0..<65)

    var body: some View {
        VStack {
            Text("\(entry.quotes![quoteNumber].quote)")
                .onReceive(NotificationCenter.default.publisher(for:
                    UIApplication.significantTimeChangeNotification)) { _ in
                    quoteNumber = Int.random(in: 0..<65)
                }
        }
        .widgetBackground(Color.black)
    }
}

struct ProgressWidgetEntryView: View {
    var entry: Provider.Entry
    var progress: CGFloat = 500
    var maxValue: CGFloat = 300

    var totalPoints: CGFloat {
        var totalPoints = 0
        for point in entry.points {
            if point.completionDate?.formatted(
                date: .complete, time: .omitted) == Date().formatted(date: .complete, time: .omitted) {
                totalPoints += Int(point.amount)
            } else {

            }
        }
        return CGFloat(totalPoints)
    }

    var body: some View {
        Spacer()
        HStack {
            Spacer()
            ZStack(alignment: .leading) {
                HalfCircleShape()
                    .stroke(style: StrokeStyle(lineWidth: 20, lineCap: .round, lineJoin: .round))
                    .foregroundStyle(.gray.opacity(0.3))
                    .frame(width: 100, height: 100)

                HalfCircleShape().trim(from: 0, to: (totalPoints / maxValue))
                    .stroke(style: StrokeStyle(lineWidth: 20, lineCap: .round, lineJoin: .round))
                    .foregroundStyle(LinearGradient(gradient: Gradient(colors: [.blue, .indigo]),
                                                    startPoint: .leading, endPoint: .trailing))
                    .frame(width: 100, height: 100)
            }
            Spacer()
        }
        .widgetBackground(Color.black)
    }
}

struct HalfCircleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addArc(center: CGPoint(x: rect.midX, y: rect.midY), radius: rect.width / 2,
                    startAngle: Angle(degrees: 180), endAngle: Angle(degrees: 0), clockwise: false)
        return path
    }
}

@main
struct ProjectWidgets: WidgetBundle {
    var body: some Widget {
        SimpleProjectWidget()
        ComplexProjectWidget()
        ProgressWidget()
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

struct ProgressWidget: Widget {
    let kind: String = "ProgressWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            ProgressWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Up next")
        .description("Your most important items.")
        .supportedFamilies([.systemSmall])
        .contentMarginsDisabled()
    }
}

// struct ProjectWidget_Previews: PreviewProvider {
//    static var previews: some View {
//        ProjectWidgetEntryView(entry: SimpleEntry(date: Date(), items:
//                                                    [Item.example, Item.example, Item.example], quotes: nil))
//        .previewContext(WidgetPreviewContext(family: .systemSmall))
//    }
// }
//
// struct MultiProjectWidget_Previews: PreviewProvider {
//    static var previews: some View {
//        ProjectWidgetMultipleEntryView(entry: SimpleEntry(date: Date(), items: [Item.example], quotes: Quote.allQuotes))
//            .previewContext(WidgetPreviewContext(family: .systemSmall))
//    }
// }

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

struct ToggleButton: AppIntent {

    static var title: LocalizedStringResource = .init(stringLiteral: "Toggle completion state")

    @Parameter(title: "Completion ID")
    var id: String

    init() {

    }

    init(id: String) {
        self.id = id
    }

    func perform() async throws -> some IntentResult {
        return .result()
    }

}
