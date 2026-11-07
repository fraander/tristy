//
//  TristyApp.swift
//  Tristy
//
//  Created by Frank Anderson on 10/8/22.
//

import CloudKitSyncMonitor
import SwiftData
import SwiftUI
import AppIntents

#if os(macOS)
import AppKit
final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            NSApp.activate(ignoringOtherApps: true)
            NSApp.windows.first?.makeKeyAndOrderFront(nil)
        }
        return true
    }
}
#endif

@main
struct TristyApp: App {

    let container: ModelContainer

    init() {
        IntentProvider.updateAppShortcutParameters()
        container = SharedContainer.container
        SyncMonitor.default.startMonitoring()
        
#if os(macOS)
        NSWindow.allowsAutomaticWindowTabbing = false
#endif
    }
    
    @FocusedValue(Router.self) var focusedRouter: Router?
    @FocusedValue(AddBarService.self) var addBarService: AddBarService?

    #if os(macOS)
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    #endif
    
    var body: some Scene {
    #if os(macOS)
        Window("Shopping list", id: "tristy.shoppinglist") {
            AppView()
                .modelContainer(container)
        }
        .commands {
            // Remove New Window / ⌘N entirely
            CommandGroup(replacing: .newItem) { }
            // Preserve existing custom actions that were previously in the .newItem replacement group
            CommandGroup(after: .newItem) {
                Button("Create New Grocery") {
                    focusedRouter?.presentSheet(.grocery(.new))
                }
                .disabled(focusedRouter == nil)
                .keyboardShortcut("n", modifiers: [.command, .shift])

                Button("Add Grocery to List") {
                    addBarService?.isSearching = true
                }
                .disabled(addBarService == nil)
                .keyboardShortcut("n", modifiers: [.command])
            }
            
            // Toolbar mirrors
            CommandMenu("Groceries") {
                ForEach(Array(GroceryList.allCases.enumerated()), id: \.element) { index, list in
                    Button("Move to \(list.name)", systemImage: list.symbolName) {
                        focusedRouter?.moveSelection(to: list)
                    }
                    .keyboardShortcut(KeyEquivalent(Character("\(index + 1)")), modifiers: [.command/*, .shift*/])
                    .disabled(focusedRouter?.hasSelection != true)
                }
                
                Divider()
                
                Button("Toggle Completed", systemImage: Symbols.complete) {
                    focusedRouter?.toggleSelectionCompleted()
                }
                .keyboardShortcut("k", modifiers: [.command])
                .disabled(focusedRouter?.hasSelection != true)
                
                Button("Get Info", systemImage: Symbols.info) {
                    focusedRouter?.presentInfoForSelection()
                }
                .keyboardShortcut("i", modifiers: [.command])
                .disabled(focusedRouter?.hasSelection != true)
            }
        }

        SwiftUI.Settings {
            SettingsView()
                .modelContainer(container)
//                .frame(minWidth: 480, idealWidth: 480, maxWidth: 480,
//                       minHeight: 600, idealHeight: 600, maxHeight: .infinity)
        }
        .windowToolbarStyle(.unifiedCompact)
        .windowResizability(.contentSize)
    #else
        WindowGroup(id: "main") {
            AppView()
                .modelContainer(container)
        }
    #endif
    }
}
