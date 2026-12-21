//
//  Grocery+findForID.swift
//  Tristy
//
//  Created by frank on 12/19/26.
//

import SwiftData


extension Grocery {
    func getGroceriesForIDs(router: Router, in modelContext: ModelContext) -> [Grocery] {
        let ids = router.selectedGroceries
        let fetched: [Grocery] = ids.compactMap { id in
            modelContext.model(for: id) as? Grocery
        }
        if fetched.isEmpty {
            print("Could not fetch for IDs: \(router.selectedGroceries)")
        }
        return fetched
    }
}

extension Grocery {
    // MARK: Examples -
    static let examples: [Grocery] = [
        // Active list items
        Grocery(list: .active, title: "Milk", quantity: 1, unit: "gallon", store: GroceryStore.examples.randomElement()),
        Grocery(list: .active, title: "Bread", completed: true, pinned: true),
        Grocery(list: .active, title: "Eggs", importance: .very),
        Grocery(list: .active, title: "Bananas", notes: "Not too ripe", store: GroceryStore.examples.randomElement()),
        Grocery(list: .active, title: "Chicken Breast", notes: "Organic if available", importance: .somewhat, pinned: true, quantity: 2, unit: "lbs"),
        Grocery(list: .active, title: "Rice", pinned: true, store: GroceryStore.examples.randomElement()),
        Grocery(list: .active, title: "Onions", completed: true),
        Grocery(list: .active, title: "Tomatoes", certainty: true),
        Grocery(list: .active, title: "Cheese", notes: "Sharp cheddar"),
        Grocery(list: .active, title: "Apples", completed: true),
        
        // Next time list
        Grocery(list: .nextTime, title: "Ground Beef", notes: "85/15 lean", store: GroceryStore.examples.randomElement()),
        Grocery(list: .nextTime, title: "Pasta"),
        Grocery(list: .nextTime, title: "Olive Oil", notes: "Extra virgin", pinned: true),
        Grocery(list: .nextTime, title: "Yogurt", certainty: true, quantity: 6, unit: "cups"),
        Grocery(list: .nextTime, title: "Spinach", importance: .somewhat, store: GroceryStore.examples.randomElement()),
        Grocery(list: .nextTime, title: "Carrots", store: GroceryStore.examples.randomElement()),
        Grocery(list: .nextTime, title: "Bell Peppers", notes: "Mix of colors", pinned: true),
        Grocery(list: .nextTime, title: "Garlic"),
        Grocery(list: .nextTime, title: "Potatoes", quantity: 5, unit: "lbs"),
        Grocery(list: .nextTime, title: "Salmon", importance: .very, pinned: true),
        
        // Archive
        Grocery(list: .archive, title: "Broccoli", completed: true, notes: "Got frozen instead", pinned: true),
        Grocery(list: .archive, title: "Orange Juice", completed: true, store: GroceryStore.examples.randomElement()),
        Grocery(list: .archive, title: "Butter", completed: true, notes: "Unsalted"),
        Grocery(list: .archive, title: "Cereal", completed: true, store: GroceryStore.examples.randomElement()),
        Grocery(list: .archive, title: "Strawberries", completed: true, pinned: true),
        Grocery(list: .archive, title: "Avocados", completed: true),
        Grocery(list: .archive, title: "Lemon", completed: true, store: GroceryStore.examples.randomElement()),
        Grocery(list: .archive, title: "Mushrooms", completed: true),
        Grocery(list: .archive, title: "Frozen Peas", completed: true, pinned: true, store: GroceryStore.examples.randomElement()),
        Grocery(list: .archive, title: "Canned Beans", completed: true, notes: "Black beans and chickpeas")
    ]
}
