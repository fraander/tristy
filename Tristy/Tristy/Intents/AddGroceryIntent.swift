//
//  AddGroceryIntent.swift
//  Tristy
//
//  Created by frank on 8/29/26.
//

import AppIntents
import SwiftData

struct IntentProvider: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: AddGroceryIntent(),
            phrases: [
                "Add a grocery to \(.applicationName)",
                "Create a grocery in \(.applicationName)",
                "Add to my grocery list in \(.applicationName)",
                "Add to my next shopping list in \(.applicationName)"
            ],
            shortTitle: "Add grocery",
            systemImageName: "cart.badge.plus"
        )
    }
}


struct AddGroceryIntent: AppIntent {
    static var title: LocalizedStringResource = "Add grocery"
    static var description = IntentDescription("Add a grocery to your Today list.")
    
    @Parameter(title: "Grocery", requestValueDialog: "What grocery do you want to add to your list?")
    var grocery: String
    
    // Helps iOS/Siri understand how the intent behaves
    static var openAppWhenRun: Bool = true
    
    // Adds a clean sentence in the Shortcuts app
    static var parameterSummary: some ParameterSummary {
        Summary("Add \(\.$grocery) to Tristy")
    }
    
    
    func perform() async throws -> some ProvidesDialog {
        let context = ModelContext(SharedContainer.container) 
        
        let target = normalized(grocery)
        let all = try context.fetch(FetchDescriptor<Grocery>())
        
        let candidates = all.filter { normalized($0.title) == target }
        
        if let candidate = candidates.first {
            
            if candidate.listEnum == .active {
                return .result(dialog: IntentDialog(stringLiteral: "\(grocery) was already in your list."))
            }
            
            candidate.setList(.active)
            try context.save()
            
            return .result(dialog: IntentDialog(stringLiteral: "Moved \(grocery) to your list."))
        } else {
            context.insert(Grocery(list: .active, title: grocery))
            try context.save()
            
            return .result(dialog: IntentDialog(stringLiteral: "Created \(grocery) in your list."))
        }
    }
    
    private func normalized(_ string: String?) -> String {
        (string ?? "")
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}
