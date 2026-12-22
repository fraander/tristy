//
//  CheckboxView.swift
//  Tristy
//
//  Created by refactor.

import SwiftUI
import SwiftData
import WidgetKit

struct CheckboxView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var grocery: Grocery
    
    var body: some View {
        Button("Complete grocery", systemImage: Symbols.complete) {
            let title = grocery.title
            let nowCompleted = !grocery.isCompleted
            
            grocery.setCompleted(to: nowCompleted)
            try? modelContext.save()
            
            let remainingActiveCount = (try? modelContext.fetch(FetchDescriptor<Grocery>()))?
                .filter { $0.listEnum == .active && !$0.isCompleted }
                .count ?? 0
            
            WidgetCenter.shared.reloadTimelines(ofKind: "GroceryListWidget")
            
            guard nowCompleted else { return }
            #if os(iOS)
            Task {
                await GroceryLiveActivityManager.syncAfterCheckingOff(
                    remainingCount: remainingActiveCount,
                    completedTitle: title
                )
            }
            #endif
        }
        .symbolToggleEffect(grocery.isCompleted, activeVariant: .circle.fill, inactiveVariant: .circle)
        .labelStyle(.iconOnly)
        .buttonStyle(.plain)
        .foregroundColor(grocery.isCompleted ? .mint : .accentColor)
        .animation(.easeOut(duration: 0.25), value: grocery.isCompleted)
        .font(.system(.title2))
    }
}
