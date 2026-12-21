import WidgetKit
import SwiftUI

@main
struct TristyWidgetBundle: WidgetBundle {
    var body: some Widget {
        TristyWidget()
        TristyWidgetControl()
        TristyWidgetLiveActivity()
        GroceryListWidget()
    }
}
