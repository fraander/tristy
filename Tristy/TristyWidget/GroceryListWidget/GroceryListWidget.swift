//
//  GroceryListEntry.swift
//  Tristy
//
//  Created by frank on 12/19/26.
//

import AppIntents
import SwiftData
import SwiftUI
import WidgetKit

struct GroceryWidgetItem: Identifiable, Hashable {
    let id: String
    let title: String
}

private func groceryWidgetID(for grocery: Grocery) -> String {
    String(describing: grocery.persistentModelID)
}

struct ToggleGroceryIntent: AppIntent {
    static var title: LocalizedStringResource = "Toggle grocery"
    static var description = IntentDescription("Mark a grocery as complete.")
    
    @Parameter(title: "Grocery ID")
    var groceryID: String
    
    init() {}
    
    init(groceryID: String) {
        self.groceryID = groceryID
    }
    
    func perform() async throws -> some IntentResult {
        let context = ModelContext(SharedContainer.container)
        let allGroceries = try context.fetch(FetchDescriptor<Grocery>())
        
        guard let grocery = allGroceries.first(where: { groceryWidgetID(for: $0) == groceryID }) else {
            return .result()
        }
        
        let completedTitle = grocery.title?.trimmingCharacters(in: .whitespacesAndNewlines)
        grocery.setCompleted(to: true)
        try context.save()
        
        let remainingActiveCount = allGroceries.filter { item in
            guard item.listEnum == .active && !item.isCompleted else { return false }
            let trimmed = (item.title ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            return !trimmed.isEmpty
        }.count
        
        #if os(iOS)
        await GroceryLiveActivityManager.syncAfterCheckingOff(
            remainingCount: remainingActiveCount,
            completedTitle: completedTitle?.isEmpty == false ? completedTitle : nil
        )
        #endif
        
        WidgetCenter.shared.reloadTimelines(ofKind: "GroceryListWidget")
        return .result()
    }
}

struct GroceryListEntry: TimelineEntry {
    let date: Date
    let items: [GroceryWidgetItem]
    let totalActiveCount: Int
}

struct GroceryListProvider: TimelineProvider {
    func placeholder(in context: Context) -> GroceryListEntry {
        GroceryListEntry(
            date: .now,
            items: [
                GroceryWidgetItem(id: "1", title: "Milk"),
                GroceryWidgetItem(id: "2", title: "Eggs"),
                GroceryWidgetItem(id: "3", title: "Avocados"),
                GroceryWidgetItem(id: "4", title: "Sourdough")
            ],
            totalActiveCount: 6
        )
    }
    
    func getSnapshot(in context: Context, completion: @escaping (GroceryListEntry) -> Void) {
        completion(loadEntry())
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<GroceryListEntry>) -> Void) {
        let entry = loadEntry()
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: 30, to: .now) ?? .now.addingTimeInterval(1800)
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }
    
    private func loadEntry() -> GroceryListEntry {
        let context = ModelContext(SharedContainer.container)
        let allGroceries = (try? context.fetch(FetchDescriptor<Grocery>())) ?? []
        
        let activeItems: [GroceryWidgetItem] = allGroceries
            .filter { $0.listEnum == .active && !$0.isCompleted }
            .compactMap { grocery -> GroceryWidgetItem? in
                let trimmed = (grocery.title ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                guard !trimmed.isEmpty else { return nil }
                return GroceryWidgetItem(id: groceryWidgetID(for: grocery), title: trimmed)
            }
        
        return GroceryListEntry(
            date: .now,
            items: activeItems,
            totalActiveCount: activeItems.count
        )
    }
}

struct GroceryListWidgetView: View {
    @Environment(\.widgetFamily) private var family
    var entry: GroceryListEntry
    
    private var columnCount: Int {
        switch family {
            case .systemSmall:
                1
            case .systemMedium, .systemLarge, .systemExtraLargePortrait:
                2
            case .systemExtraLarge:
                3
            default:
                1
        }
    }
    
    private var maxVisibleItems: Int {
        switch family {
            case .systemSmall: 3
            case .systemMedium: 6
            case .systemLarge: 14
            case .systemExtraLargePortrait: 20
            case .systemExtraLarge: 24
            default: 4
        }
    }
    
    private var visibleItems: ArraySlice<GroceryWidgetItem> {
        entry.items.prefix(maxVisibleItems)
    }
    
    private var remainingCount: Int {
        max(0, entry.totalActiveCount - visibleItems.count)
    }
    
    private var gridColumns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 10, alignment: .top), count: columnCount)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Groceries")
                    .font(.headline)
                Spacer()
                if entry.totalActiveCount > 0 {
                    Text("\(entry.totalActiveCount)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
            }
            
            if visibleItems.isEmpty {
                Spacer(minLength: 0)
                Text("List is empty")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
            } else {
                LazyVGrid(columns: gridColumns, alignment: .leading, spacing: 6) {
                    ForEach(visibleItems) { item in
                        Button(intent: ToggleGroceryIntent(groceryID: item.id)) {
                            HStack(spacing: 6) {
                                Image(systemName: "circle")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                Text(item.title)
                                    .font(.subheadline)
                                    .lineLimit(1)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                Spacer(minLength: 0)
            }
            
            HStack(spacing: 8) {
                if remainingCount > 0 {
                    Text("+\(remainingCount) more")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .monospacedDigit()
                }
                
                Spacer(minLength: 0)
                
                if let addURL = URL(string: "tristy://add-grocery") {
                    Link(destination: addURL) {
                        AddButton()
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct GroceryListWidget: Widget {
    let kind: String = "GroceryListWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: GroceryListProvider()) { entry in
            GroceryListWidgetView(entry: entry)
        }
        .configurationDisplayName("Grocery List")
        .description("View active groceries, overflow count, and add a new item.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .systemLarge,
            .systemExtraLarge,
            .systemExtraLargePortrait
        ])
    }
}

#Preview("Small", as: .systemSmall) {
    GroceryListWidget()
} timeline: {
    GroceryListEntry(
        date: .now,
        items: [
            GroceryWidgetItem(id: "1", title: "Milk"),
            GroceryWidgetItem(id: "2", title: "Eggs"),
            GroceryWidgetItem(id: "3", title: "Apples"),
            GroceryWidgetItem(id: "4", title: "Bread")
        ],
        totalActiveCount: 6
    )
}

#Preview("Medium", as: .systemMedium) {
    GroceryListWidget()
} timeline: {
    GroceryListEntry(
        date: .now,
        items: [
            GroceryWidgetItem(id: "1", title: "Milk"),
            GroceryWidgetItem(id: "2", title: "Eggs"),
            GroceryWidgetItem(id: "3", title: "Apples"),
            GroceryWidgetItem(id: "4", title: "Bread"),
            GroceryWidgetItem(id: "5", title: "Oats"),
            GroceryWidgetItem(id: "6", title: "Spinach")
        ],
        totalActiveCount: 9
    )
}

#Preview("Large", as: .systemLarge) {
    GroceryListWidget()
} timeline: {
    GroceryListEntry(
        date: .now,
        items: [
            GroceryWidgetItem(id: "1", title: "Milk"),
            GroceryWidgetItem(id: "2", title: "Eggs"),
            GroceryWidgetItem(id: "3", title: "Apples"),
            GroceryWidgetItem(id: "4", title: "Bread"),
            GroceryWidgetItem(id: "5", title: "Oats"),
            GroceryWidgetItem(id: "6", title: "Spinach"),
            GroceryWidgetItem(id: "7", title: "Chicken"),
            GroceryWidgetItem(id: "8", title: "Rice"),
            GroceryWidgetItem(id: "9", title: "Garlic"),
            GroceryWidgetItem(id: "10", title: "Yogurt"),
            GroceryWidgetItem(id: "11", title: "Coffee")
        ],
        totalActiveCount: 13
    )
}

#if os(iOS) || os(visionOS)
#Preview("Extra Large", as: .systemExtraLarge) {
    GroceryListWidget()
} timeline: {
    GroceryListEntry(
        date: .now,
        items: (1...18).map { GroceryWidgetItem(id: "\($0)", title: "Item \($0)") },
        totalActiveCount: 20
    )
}

#Preview("Extra Large Portrait", as: .systemExtraLargePortrait) {
    GroceryListWidget()
} timeline: {
    GroceryListEntry(
        date: .now,
        items: (1...16).map { GroceryWidgetItem(id: "\($0)", title: "Item \($0)") },
        totalActiveCount: 18
    )
}
#endif
