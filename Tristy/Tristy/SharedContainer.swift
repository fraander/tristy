//
//  SharedModelContainer.swift
//  Tristy
//
//  Created by frank on 8/29/26.
//

import SwiftData


nonisolated enum SharedContainer {
    static let container: ModelContainer = {
        let configuration = ModelConfiguration(
            isStoredInMemoryOnly: false,
            cloudKitDatabase: .automatic
        )
        
        return try! ModelContainer(
            for: Grocery.self,
            GroceryStore.self,
            configurations: configuration
        )
    }()
}
