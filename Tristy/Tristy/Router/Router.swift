//
//  Router.swift
//  Tristy
//
//  Created by Frank Anderson on 6/12/25.
//

import Observation
import SwiftUI
import SwiftData

@Observable
class Router {
    
    var modelContext: ModelContext?
    
    init(
        sheet: TristySheet? = nil,
    ) {
        self.sheet = sheet
    }
    
    // MARK: SHEET -
    private(set) var sheet: TristySheet? = nil
    var sheetBinding: Binding<Bool> {
        .init(
            get: { self.sheet != nil },
            set: { newValue in
                if !newValue {
                    self.sheet = nil
                }
            }
        )
    }
    
    func presentSheet(_ sheet: TristySheet) {
        self.sheet = sheet
    }
    
    func dismissSheet() {
        self.sheet = nil
    }
    
    // MARK: - Selected groceries
    var selectedGroceries: Set<PersistentIdentifier> = []
    var selectedGroceriesBinding: Binding<Set<PersistentIdentifier>> {
        .init(
            get: { self.selectedGroceries },
            set: { self.selectedGroceries = $0 }
        )
    }
    
    func moveSelection(to list: GroceryList) {
        mutateSelection { $0.move(to: list) }
    }
    
    func toggleSelectionCompleted() {
        mutateSelection { $0.toggleCompleted() }
    }
    
    private var fetchedSelection: [Grocery] {
        guard let modelContext, !selectedGroceries.isEmpty else { return [] }
        let all = (try? modelContext.fetch(FetchDescriptor<Grocery>())) ?? []
        return all.filter { selectedGroceries.contains($0.persistentModelID) }
    }
    
    var hasSelection: Bool { !selectedGroceries.isEmpty }
    
    private func mutateSelection(_ action: ([Grocery]) -> [Grocery]) {
        let items = fetchedSelection
        guard !items.isEmpty else { return }
        withAnimation {
            action(items).forEach { selectedGroceries.remove($0.persistentModelID) }
        }
    }
    
    func presentInfoForSelection() {
        let items = fetchedSelection
        guard !items.isEmpty else { return }
        presentSheet(items.count == 1 ? .grocery(.single(items[0])) : .grocery(.bulk(items)))
    }
}
