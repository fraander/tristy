//
//  Grocery.swift
//  Tristy
//
//  Created by Frank Anderson on 6/12/25.
//

import SwiftData
import SwiftUI

/// A Grocery in the list
@Model
class Grocery {
    
    // MARK: Properties -
    /// Which list is the item in. [0 = active list, 1 = next time, 2 = archive]
    var list: Int?
    
    /// The name of the grocery / ingredient
    var title: String?
    /// Has the item been retrieved? [0 = no, 1 = yes]
    var completed: Int?
    
    /// Any special notes about the item, not obvious from the title.
    var notes: String?
    
    /// Shows as nothing or ? on the label. [0 = no, 1 = yes]
    var certainty: Int?
    /// Shows as nothing or ! or !! on the label. [0 = nothing, 1 = !, 2 = !!]
    var importance: Int?
    /// Is the item pinned to the .active list? [0 = no, 1 = yes]
    var pinned: Int?
    
    /// Any numeric value, either Integer or Decimal
    var quantity: Double?
    /// Stored as String, could be anything of the user's choice.
    var unit: String?
    
    /// Where in the store do you find this item?
    var category: String?
    
    @Relationship(deleteRule: .nullify, inverse: \GroceryStore.groceries)
    var store: GroceryStore? = nil
    
    // Read-only computed properties with nil handling
    var titleOrEmpty: String { title?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "" }
    var notesOrEmpty: String { notes ?? "" }
    var isCompleted: Bool { completed == 1 }
    var isUncertain: Bool { certainty == 1 }
    var isPinned: Bool { pinned == 1 }
    var listEnum: GroceryList { GroceryList(rawValue: list ?? 0) ?? .active }
    var importanceEnum: GroceryImportance { GroceryImportance(rawValue: importance ?? 0) ?? .none }
    var quantityOrEmpty: Double { self.quantity ?? 0.0 }
    var unitOrEmpty: String { self.unit?.lowercased() ?? "" }
    var categoryEnum: GroceryCategory { GroceryCategory(from: category) }
    
    // Methods for updates
    func setCompleted(to value: Bool) { completed = value ? 1 : 0 }
    func setCertainty(to value: Bool) { certainty = value ? 1 : 0 }
    func setPinned(to value: Bool) { pinned = value ? 1 : 0 }
    func setCategory(to value: GroceryCategory) { self.category = value.rawValue }
    func setList(_ value: GroceryList) {
        list = value.rawValue
        setCompleted(to: false)
    }
    func setImportance(_ value: GroceryImportance) { importance = value.rawValue }
    
    // MARK: Initializers -
    
    init(
        list: GroceryList = .active,
        title: String = "",
        completed: Bool = false,
        notes: String = "",
        certainty: Bool = false,
        importance: GroceryImportance = .none,
        pinned: Bool = false,
        quantity: Double = 0,
        unit: String = "",
        category: GroceryCategory? = nil,
        store: GroceryStore? = nil
    ) {
        self.list = list.rawValue
        self.title = title
        self.completed = completed ? 1 : 0
        self.notes = notes
        self.certainty = certainty ? 1 : 0
        self.importance = importance.rawValue
        self.pinned = pinned ? 1 : 0
        self.quantity = quantity
        self.unit = unit
        self.category = category?.rawValue ?? ""
        self.store = store
    }
    
    // MARK: Functions -
    
    /// Set complete to the opposite of its current value
    func toggleCompleted() { setCompleted(to: !isCompleted) }
    
    /// Clear all optional properties to default values.
    func clearOptionalData() {
        notes = ""
        certainty = 0
        importance = 0
        quantity = 0
        unit = ""
    }
}

