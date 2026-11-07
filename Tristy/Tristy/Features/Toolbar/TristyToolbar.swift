import SwiftData
import SwiftUI

struct TristyToolbar: ToolbarContent {
    @Environment(Router.self) private var router
    @Query private var allGroceries: [Grocery]
    
    private var selection: [Grocery] {
        allGroceries.filter { router.selectedGroceries.contains($0.persistentModelID) }
    }
    
#if os(iOS)
    @Environment(\.editMode) private var editMode
#endif
        
    @Namespace private var namespace
    
    private var isEditing: Bool {
#if os(iOS)
        return (editMode?.wrappedValue.isEditing ?? false)
        || !router.selectedGroceries.isEmpty
#else
        return !router.selectedGroceries.isEmpty
#endif
    }
    
    private var morePlacement: ToolbarItemPlacement {
#if os(iOS)
        return .topBarTrailing
#else
        return .automatic
#endif
    }
    
#if os(macOS)
    let isMac = true
#else
    let isMac = false
#endif
    
    var body: some ToolbarContent {
        if isEditing || isMac {
            let allComplete = selection.allComplete
            
            ToolbarSpacer(.fixed, placement: morePlacement)
            
            ToolbarItemGroup(placement: morePlacement) {
                ForEach(GroceryList.allCases) { list in
                    Button(list.name, systemImage: list.symbolName) {
                        router.moveSelection(to: list)
                    }
                    .disabled(!router.hasSelection)
                    .help("Move selection to \(list.name)")
                }
            }
            
            ToolbarSpacer(.fixed, placement: morePlacement)
            
            ToolbarItem(placement: morePlacement) {
                Button("Toggle completed", systemImage: Symbols.complete) {
                    router.toggleSelectionCompleted()
                }
                .symbolVariant(.circle)
                .symbolVariant(allComplete ? .fill : .none)
                .tint(allComplete ? .mint : .accent)
                .disabled(!router.hasSelection)
                .help(allComplete ? "Mark selection incomplete" : "Mark selection complete")
            }
            
#if os(macOS)
            ToolbarItem(placement: morePlacement) {
                StoresFilterMenu()
                    .help("Filter by store")
            }
#endif
        } else {
            ToolbarItemGroup(placement: morePlacement) {
                StoresFilterMenu()
            }
            
            ToolbarSpacer(placement: morePlacement)
        }
        
#if os(iOS)
        if !isEditing {
            ToolbarItem(placement: .topBarLeading) {
                Button("Settings", systemImage: Symbols.settings) {
                    router.presentSheet(.settings)
                }
                .matchedTransitionSource(id: "settings", in: namespace)
            }
        } else {
            ToolbarItem(placement: .topBarLeading) {
                Button("Info", systemImage: Symbols.info) { router.presentInfoForSelection() }
                    .disabled(!router.hasSelection)
            }
        }
        
        ToolbarSpacer(.fixed, placement: .topBarLeading)
        
        ToolbarItem(placement: .topBarLeading) {
            EditButton()
        }
#endif
    }
}

