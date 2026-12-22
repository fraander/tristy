import WidgetKit
import SwiftUI
import AppIntents

struct GroceryWidgetEntry: TimelineEntry {
    let date: Date
}

struct GroceryWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> GroceryWidgetEntry {
        GroceryWidgetEntry(date: .now)
    }
    
    func getSnapshot(in context: Context, completion: @escaping (GroceryWidgetEntry) -> Void) {
        completion(GroceryWidgetEntry(date: .now))
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<GroceryWidgetEntry>) -> Void) {
        completion(Timeline(entries: [GroceryWidgetEntry(date: .now)], policy: .never))
    }
}

struct TristyWidgetEntryView: View {
    var entry: GroceryWidgetEntry
    
    var body: some View {
        if let addURL = URL(string: "tristy://add-grocery") {
            Link(destination: addURL) {
                VStack(spacing: 8) {
                    Image(systemName: "cart.badge.plus")
                        .font(.largeTitle)
                    Text("Add Grocery")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .buttonStyle(.plain)
            .containerBackground(.fill.tertiary, for: .widget)
        }
    }
}

struct TristyWidget: Widget {
    let kind: String = "TristyWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: GroceryWidgetProvider()) { entry in
            TristyWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Add Grocery")
        .description("Quickly add an item to your Tristy shopping list.")
        #if os(iOS)
        .supportedFamilies([.systemSmall, .accessoryCircular, .accessoryRectangular])
        #else
        .supportedFamilies([.systemSmall])
        #endif
    }
}

#Preview("Small", as: .systemSmall) {
    TristyWidget()
} timeline: {
    GroceryWidgetEntry(date: .now)
}

#Preview("Medium", as: .systemMedium) {
    TristyWidget()
} timeline: {
    GroceryWidgetEntry(date: .now)
}

#Preview("Large", as: .systemLarge) {
    TristyWidget()
} timeline: {
    GroceryWidgetEntry(date: .now)
}
