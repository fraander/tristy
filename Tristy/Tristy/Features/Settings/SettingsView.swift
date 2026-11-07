//
//  SettingsView.swift
//  Tristy
//
//  Created by Frank Anderson on 6/12/25.
//

import SwiftUI

struct SettingsView: View {

        
    var content: some View {
        List {
            Section("Share") { ShareActions() }
            
            CaptionedListRow(caption: Settings.MinimizeAddBar.caption) {
                Settings.MinimizeAddBar.Toggle()
            }
            
            Section("Lists") {
//                TabActions()
                SortActions()
                
                CaptionedListRow(caption: Settings.HideCompleted.caption) {
                    Settings.HideCompleted.Toggle()
                }
                
                CaptionedListRow(caption: Settings.CollapsibleSections.caption) {
                    Settings.CollapsibleSections.Toggle()
                }
                
                
            }
            
            
            IconActions()
            
            Section("Stores") { StoreActions() }
            
            Section("iCloud") { SyncStatusView() }
            
            Section("Data Actions") { DataActions() }
        }
    }
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        #if os(iOS)
        NavigationView {
            content
            .tint(.accent)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: Symbols.dismissSheet) {
                        dismiss()
                    }
                    .tint(.accent)
                }
            }
        }
        #else
        NavigationStack {
            VStack {
                content
            }
            .frame(minWidth: 480, idealWidth: 480, maxWidth: 480,
                   minHeight: 600, maxHeight: .infinity)
        }
        #endif
    }
}

#Preview("In SettingsView context", traits: .sampleData) {
    SettingsView()
}
