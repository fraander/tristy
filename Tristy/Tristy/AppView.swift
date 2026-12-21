import SwiftUI

struct AppView: View {
    
    @Environment(\.scenePhase) private var scenePhase
    @State var router = Router()
    @State var addBarService = AddBarService()
    
    private let appGroupSuite = "group.com.frank.TristyGroceries"
    private let pendingAddGroceryKey = "shouldPresentAddGrocery"
    
    var body: some View {
        ContentView()
            .environment(router)
            .focusedSceneValue(router)
            .environment(addBarService)
            .focusedSceneValue(addBarService)
            .onOpenURL { url in
                guard url.scheme?.lowercased() == "tristy",
                      url.host?.lowercased() == "add-grocery" else { return }
                
                activateAddGrocery()
            }
            .onChange(of: scenePhase) { _, newPhase in
                guard newPhase == .active else { return }
                consumePendingAddGroceryFlag()
            }
    }
    
    private func consumePendingAddGroceryFlag() {
        guard let defaults = UserDefaults(suiteName: appGroupSuite),
              defaults.bool(forKey: pendingAddGroceryKey) else { return }
        
        defaults.set(false, forKey: pendingAddGroceryKey)
        activateAddGrocery()
    }
    
    private func activateAddGrocery() {
        addBarService.isSearching = true
        print("Searching")
    }
}
