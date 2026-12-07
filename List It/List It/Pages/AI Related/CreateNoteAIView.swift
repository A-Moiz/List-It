//
//  CreateNoteAIView.swift
//  List It
//
//  Created by Abdul Moiz on 29/10/2026.
//

import SwiftUI

@available(iOS 26.0, *)
struct CreateNoteAIView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("appAppearance") private var appearance: AppAppearance = .device
    @State private var manager = FoundationModelManager()
    @State private var naturalLanguageInput: String = ""
    @State private var selectedMode: AIFeatureMode = .noteOutline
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
                        busyTitle: "Drafting note…",
                        isBusy: manager.isGenerating,
                        action: triggerGeneration
                    )
                    
                    if hasOutput {
                        Divider()
                        
                        AIOutputSection(
                            manager: manager,
                            applyTitle: onInsert == nil ? nil : "Insert into Note",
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
            ForEach([AIFeatureMode.noteOutline, AIFeatureMode.noteTemplate, AIFeatureMode.noteBrainstorm], id: \.self) { mode in
                Label(mode.rawValue, systemImage: mode.icon)
                    .tag(mode)
            }
        }
        .pickerStyle(.segmented)
    }
    
    // MARK: - Dynamic text
    private var inputHeaderTitle: String {
        switch selectedMode {
        case .noteOutline: "What topic do you want an outline for?"
        case .noteTemplate: "What kind of template do you need?"
        case .noteBrainstorm: "What is your creative spark or topic?"
        default: "Enter your request"
        }
    }
    
    private var inputPlaceholder: String {
        switch selectedMode {
        case .noteOutline: "e.g., History of the UK"
        case .noteTemplate: "e.g., 1-on-1 meeting with manager"
        case .noteBrainstorm: "e.g., Feature ideas for an iOS habit tracker"
        default: "Type here..."
        }
    }
    
    private var buttonTitle: String {
        switch selectedMode {
        case .noteOutline: "Generate Outline"
        case .noteTemplate: "Create Template"
        case .noteBrainstorm: "Brainstorm Ideas"
        default: "Generate"
        }
    }
    
    // MARK: - Actions
    private func triggerGeneration() {
        Task {
            switch selectedMode {
            case .noteOutline:
                await manager.generateNoteOutline(for: naturalLanguageInput)
            case .noteTemplate:
                await manager.generateSmartTemplate(for: naturalLanguageInput)
            case .noteBrainstorm:
                await manager.brainstormAndIdeate(for: naturalLanguageInput)
            default:
                break
            }
        }
    }
}
