//
//  GroceryLiveActivity.swift
//  Tristy
//
//  Created by frank on 12/20/26.
//

#if os(iOS)

import ActivityKit
import Foundation
import SwiftUI
import WidgetKit

struct GroceryShoppingAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var remainingCount: Int
        var lastCompletedTitle: String?
    }
    
    var listTitle: String
}

enum GroceryLiveActivityManager {
    static func syncAfterCheckingOff(remainingCount: Int, completedTitle: String?) async {
        let auth = ActivityAuthorizationInfo()
        let clampedCount = max(0, remainingCount)
        let state = GroceryShoppingAttributes.ContentState(
            remainingCount: clampedCount,
            lastCompletedTitle: completedTitle
        )
        
        print(
            "[LA] enabled=\(auth.areActivitiesEnabled) remaining=\(clampedCount) existing=\(Activity<GroceryShoppingAttributes>.activities.count)"
        )
        
        let activities = Activity<GroceryShoppingAttributes>.activities
        
        if clampedCount <= 0 {
            for activity in activities {
                await activity.end(
                    ActivityContent(state: state, staleDate: nil),
                    dismissalPolicy: .default
                )
            }
            return
        }
        
        if let current = activities.first {
            await current.update(ActivityContent(state: state, staleDate: nil))
            print("[LA] updated id=\(current.id) -> \(clampedCount) left")
        } else {
            let attributes = GroceryShoppingAttributes(listTitle: "Groceries")
            do {
                let activity = try Activity.request(
                    attributes: attributes,
                    content: ActivityContent(state: state, staleDate: nil),
                    pushType: nil
                )
                print("[LA] requested id=\(activity.id) state=\(activity.content.state)")
            } catch {
                print("[LA] Activity.request FAILED: \(error)")
            }
        }
    }
}

struct TristyWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: GroceryShoppingAttributes.self) { context in
            HStack(spacing: 12) {
                Image(systemName: "cart.fill")
                    .font(.title3)
                    .foregroundStyle(Color.accentColor)
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(context.state.remainingCount) left")
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .monospacedDigit()
                    if let last = context.state.lastCompletedTitle, !last.isEmpty {
                        Text("Checked off \(last)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                Spacer()
                Text(context.attributes.listTitle)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
            }
            .padding()
            .widgetAccentable() // lets tinted/accented modes tint the cart icon cleanly
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 6) {
                        Image(systemName: "cart.fill")
                            .font(.subheadline)
                            .foregroundStyle(.tint)
                        Text("\(context.state.remainingCount) left")
                            .font(.headline.weight(.semibold))
                            .monospacedDigit()
                            .lineLimit(1)
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(context.attributes.listTitle)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    if let last = context.state.lastCompletedTitle, !last.isEmpty {
                        HStack(spacing: 5) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Text("Checked off \(last)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .truncationMode(.tail)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 2)
                    }
                }
            } compactLeading: {
                Image(systemName: "cart")
            } compactTrailing: {
                Text("\(context.state.remainingCount)")
                    .monospacedDigit()
            } minimal: {
                Text("\(context.state.remainingCount)")
                    .monospacedDigit()
            }
        }
    }
}

#Preview(
    "Lock Screen",
    as: .content,
    using: GroceryShoppingAttributes(listTitle: "Groceries")
) {
    TristyWidgetLiveActivity()
} contentStates: {
    GroceryShoppingAttributes.ContentState(
        remainingCount: 5,
        lastCompletedTitle: "Bananas"
    )
    
    GroceryShoppingAttributes.ContentState(
        remainingCount: 1,
        lastCompletedTitle: "Apples"
    )
    
    GroceryShoppingAttributes.ContentState(
        remainingCount: 0,
        lastCompletedTitle: "Onions"
    )
}

#endif
