//
//  TaskAIDescriptionView.swift
//  List It
//
//  Created by Abdul Moiz on 28/10/2026.
//

import SwiftUI
import Foundation
import FoundationModels

@available(iOS 26.0, *)
struct CreateTaskAIView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("appAppearance") private var appearance: AppAppearance = .device
    @State private var manager = FoundationModelManager()
    @State private var naturalLanguageInput: String = ""
    @State private var selectedMode: AIFeatureMode = .breakdown
    @State private var didCopy: Bool = false
    var onInsert: ((String) -> Void)? = nil
    private var hasOutput: Bool {
        !manager.aiResponse.isEmpty || manager.errorMessage != nil
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    modeSelector
                    
                    Divider()
                    
                    AIPromptInput(
                        heading: inputHeaderTitle,
                        placeholder: inputPlaceholder,
                        text: $naturalLanguageInput,
                        buttonTitle: buttonTitle,
                        busyTitle: "Analysing & structuring…",
                        isBusy: manager.isGenerating,
                        action: triggerGeneration
                    )
                    
                    if hasOutput {
                        Divider()
                        
                        AIOutputSection(
                            manager: manager,
                            applyTitle: onInsert == nil ? nil : "Insert into Description",
                            onApply: {
                                onInsert?(manager.aiResponse)
                                dismiss()
                            },
                            onRegenerate: triggerGeneration
                        )
                    }
                }
                .padding(20)
            }
            .scrollDismissesKeyboard(.immediately)
            .background(appearance.backgroundColor ?? Color(.systemGroupedBackground))
            .navigationTitle("AI Assistant")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                    }
                }
            }
        }
    }
    
    // MARK: - Mode
    private var modeSelector: some View {
        Picker("Engine Mode", selection: $selectedMode) {
            ForEach([AIFeatureMode.breakdown, AIFeatureMode.planner], id: \.self) { mode in
                Label(mode.rawValue, systemImage: mode.icon)
                    .tag(mode)
            }
        }
        .pickerStyle(.segmented)
    }
    
    // MARK: - Dynamic text
    private var inputHeaderTitle: String {
        switch selectedMode {
        case .breakdown: "What do you need broken down?"
        case .planner: "Describe the deep plan/routine you want built"
        default: ""
        }
    }
    
    private var inputPlaceholder: String {
        switch selectedMode {
        case .breakdown: "e.g., Clean the messy kitchen"
        case .planner: "e.g., Full body workout focusing on belly fat loss"
        default: ""
        }
    }
    
    private var buttonTitle: String {
        switch selectedMode {
        case .breakdown: "Generate Subtasks"
        case .planner: "Generate Deep Plan"
        default: ""
        }
    }
    
    // MARK: - Actions
    private func triggerGeneration() {
        Task {
            await manager.generateSmartContent(for: naturalLanguageInput, mode: selectedMode)
        }
    }
    
    private func copyToClipboard() {
        UIPasteboard.general.string = manager.aiResponse.strippingMarkdown()
        withAnimation(.spring()) {
            didCopy = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation {
                didCopy = false
            }
        }
    }
}
