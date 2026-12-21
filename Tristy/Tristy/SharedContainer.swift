//
//  SharedModelContainer.swift
//  Tristy
//
//  Created by frank on 8/29/26.
//

import SwiftData


nonisolated enum SharedContainer {
    static let container: ModelContainer = {
        
        let appGroupID = "group.com.frank.TristyGroceries"
        
        let configuration = ModelConfiguration(
            isStoredInMemoryOnly: false,
            groupContainer: .identifier(appGroupID),
            cloudKitDatabase: .automatic
        )
        
        return try! ModelContainer(
            for: Grocery.self,
            GroceryStore.self,
            configurations: configuration
        )
    }()
}


