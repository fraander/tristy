import AppIntents
import Foundation
import SwiftUI
import WidgetKit


struct TristyWidgetControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "com.frank.Tristy.addGroceryControl") {
            ControlWidgetButton(action: OpenAddGroceryControlIntent()) {
                Label("Add Grocery", systemImage: "cart.badge.plus")
            }
        }
        .displayName("Add Grocery")
        .description("Add an item to your Tristy list.")
    }
}
