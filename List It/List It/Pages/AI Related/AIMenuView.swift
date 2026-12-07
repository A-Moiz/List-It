//
//  AIMenuView.swift
//  List It
//
//  Created by Abdul Moiz on 29/10/2026.
//

import SwiftUI

struct AIMenuView: View {
    @Binding var activeAIMode: AIFeatureMode?
    @Binding var editedDescription: String
    
    var body: some View {
        Menu {
            Button {
                activeAIMode = .rewriteList
            } label: {
                Label("Rewrite as List", systemImage: "list.bullet")
            }
            .disabled(editedDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            
            Button {
                activeAIMode = .refine
            } label: {
                Label("Refine Description", systemImage: "sparkles")
            }
            .disabled(editedDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            
            Button {
                activeAIMode = .summarise
            } label: {
                Label("Summarise description", systemImage: AIFeatureMode.summarise.icon)
            }
            .disabled(editedDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            
            Button {
                activeAIMode = .custom
            } label: {
                Label("Custom Prompt", systemImage: AIFeatureMode.custom.icon)
            }
            .disabled(editedDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        } label: {
            HStack {
                Image(systemName: "sparkle")
                Text("AI Features")
            }
        }
    }
}
