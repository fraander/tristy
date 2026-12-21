//
//  OpenAddGroceryIntent.swift
//  Tristy
//
//  Created by frank on 12/20/26.
//


import AppIntents
import Foundation

struct OpenAddGroceryIntent: AppIntent {
    static var title: LocalizedStringResource = "Open Add Grocery"
    static var openAppWhenRun: Bool = true
    
    func perform() async throws -> some IntentResult & OpensIntent {
        guard let url = URL(string: "tristy://add-grocery") else {
            return .result(opensIntent: OpenURLIntent(URL(string: "tristy://")!))
        }
        return .result(opensIntent: OpenURLIntent(url))
    }
}

import AppIntents
import Foundation

struct OpenAddGroceryControlIntent: AppIntent {
    static var title: LocalizedStringResource = "Add Grocery"
    static var openAppWhenRun: Bool = true
    
    func perform() async throws -> some IntentResult {
        UserDefaults(suiteName: "group.com.frank.TristyGroceries")?
            .set(true, forKey: "shouldPresentAddGrocery")
        return .result()
    }
}
