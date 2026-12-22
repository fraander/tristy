import WidgetKit
import SwiftUI

@main
struct TristyWidgetBundle: WidgetBundle {
    var body: some Widget {
        TristyWidget()
        TristyWidgetControl()
        #if os(iOS)
        TristyWidgetLiveActivity()
        #endif
        GroceryListWidget()
    }
}
