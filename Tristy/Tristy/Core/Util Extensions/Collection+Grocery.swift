//
//  Collections+Grocery.swift
//  Tristy
//
//  Created by frank on 9/5/26.
//

extension Collection where Element == Grocery {
    // MARK: Predicates
    var allComplete: Bool { !isEmpty && allSatisfy(\.isCompleted) }
    var allPinned: Bool { allSatisfy { $0.isPinned || $0.listEnum != .active } }
    var allInSameList: Bool { Set(map(\.listEnum)).count == 1 }
    
    // MARK: Queries
    func movable(whenAllPinned pinned: Bool) -> [Grocery] {
        filter { pinned || !$0.isPinned || $0.listEnum != .active }
    }
    
    var destinationLists: [GroceryList] {
        let lists = Set(map(\.listEnum))
        return lists.count == 1
        ? GroceryList.allCases.filter { $0 != lists.first }
        : GroceryList.allCases
    }
    
    // MARK: Mutations
    @discardableResult
    func move(to list: GroceryList) -> [Grocery] {
        let moved = movable(whenAllPinned: allPinned)
        moved.forEach { $0.setList(list) }
        return moved
    }
    
    @discardableResult
    func toggleCompleted() -> [Grocery] {
        let target = !allComplete
        forEach { $0.setCompleted(to: target) }
        return Array(self)
    }
    
    func setCompleted(_ value: Bool) {
        forEach { $0.setCompleted(to: value) }
    }
}
