//
//  AIGenerateButton.swift
//  List It
//
//  Created by Abdul Moiz on 29/10/2026.
//

import SwiftUI
import FoundationModels

struct AIGenerateButton: View {
    var title: String
    let action: () -> Void
    
    var body: some View {
        if #available(iOS 26.0, *) {
            AvailableAIGenerateButton(title: title, action: action)
        }
    }
}

@available(iOS 26.0, *)
private struct AvailableAIGenerateButton: View {
    let title: String
    let action: () -> Void
    private var isAvailable: Bool {
        if case .available = SystemLanguageModel.default.availability {
            return true
        }
        return false
    }
    
    var body: some View {
        if isAvailable {
            Button(action: action) {
                Label(title, systemImage: "sparkles")
                    .font(.caption.weight(.semibold))
            }
            .buttonStyle(.bordered)
            .buttonBorderShape(.capsule)
            .controlSize(.small)
            .tint(Color.orange)
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }
}
