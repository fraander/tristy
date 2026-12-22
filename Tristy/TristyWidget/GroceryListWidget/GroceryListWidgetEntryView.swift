//
//  GroceryListWidgetEntryView.swift
//  Tristy
//
//  Created by frank on 12/20/26.
//

import SwiftUI
import WidgetKit

struct GroceryListWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.widgetRenderingMode) private var renderingMode
    var entry: GroceryListEntry

    private var visibleItems: [GroceryWidgetItem] {
        let limit = family == .systemSmall ? 4 : 8
        return Array(entry.items.prefix(limit))
    }

    private var overflowCount: Int {
        max(0, entry.totalActiveCount - visibleItems.count)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text("Groceries")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.primary)
                Spacer()
                Text("\(entry.totalActiveCount)")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }

            if family == .systemSmall {
                VStack(alignment: .leading, spacing: 5) {
                    ForEach(visibleItems) { item in
                        row(item)
                    }
                }
            } else {
                let midpoint = (visibleItems.count + 1) / 2
                let left = Array(visibleItems.prefix(midpoint))
                let right = Array(visibleItems.dropFirst(midpoint))

                HStack(alignment: .top, spacing: 14) {
                    VStack(alignment: .leading, spacing: 5) {
                        ForEach(left) { item in
                            row(item)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    VStack(alignment: .leading, spacing: 5) {
                        ForEach(right) { item in
                            row(item)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }

            Spacer(minLength: 4)

            HStack {
                if overflowCount > 0 {
                    Text("+\(overflowCount) more")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
                Spacer()
                Link(destination: URL(string: "tristy://add-grocery")!) {
                    Image(systemName: "plus")
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(renderingMode == .accented ? Color.primary : Color .white)
                        .frame(width: 30, height: 30)
                        .background(
                            Circle()
                                .fill(renderingMode == .accented ? Color.primary.opacity(0.18) : Color.accentColor)
                        )
                }
            }
        }
        .padding(.top, 2)
    }

    private func row(_ item: GroceryWidgetItem) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "circle")
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(item.title)
                .font(.subheadline)
                .foregroundStyle(.primary)
                .lineLimit(1)
                .truncationMode(.tail)
        }
    }
}
