//
//  TaskDescriptionTransformView.swift
//  List It
//
//  Created by Abdul Moiz on 28/10/2026.
//

import SwiftUI

@available(iOS 26.0, *)
struct DescriptionTransformView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("appAppearance") private var appearance: AppAppearance = .device
    @State private var manager = FoundationModelManager()
    @State private var customPromptInput: String = ""
    @State private var didCopy: Bool = false
    let initialDescription: String
    let mode: AIFeatureMode
    var onApply: ((String) -> Void)? = nil
    private var showsCustomInput: Bool {
        mode == .custom && manager.aiResponse.isEmpty && !manager.isGenerating && manager.errorMessage == nil
    }
    private var showsOutput: Bool {
        mode != .custom || !manager.aiResponse.isEmpty || manager.isGenerating || manager.errorMessage != nil
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if showsCustomInput {
                        AIPromptInput(
                            heading: "Custom instructions",
                            placeholder: "e.g., Rewrite to be simpler",
                            text: $customPromptInput,
                            buttonTitle: "Run Custom Prompt",
                            busyTitle: "Processing…",
                            isBusy: manager.isGenerating,
                            action: runTransformation
                        )
                    }
                    
                    if showsOutput {
                        outputSection
                    }
                }
                .padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(appearance.backgroundColor ?? Color(.systemGroupedBackground))
            .navigationTitle(mode.rawValue)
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
            .task {
                if mode != .custom {
                    runTransformation()
                }
            }
        }
    }
    
    // MARK: - Output
    private var outputSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(headerTitle)
                .font(.subheadline.weight(.semibold))
            
            AIOutputSection(
                manager: manager,
                loadingText: "Processing text…",
                applyTitle: onApply == nil ? nil : "Replace Description",
                onApply: {
                    onApply?(manager.aiResponse)
                    dismiss()
                },
                onRegenerate: runTransformation
            )
        }
    }
    
    private var headerTitle: String {
        switch mode {
        case .rewriteList: "Formatted List Output"
        case .refine: "Refined Text Output"
        case .summarise: "Summary Output"
        case .custom: "Custom AI Output"
        default: "AI Output"
        }
    }
    
    // MARK: - Actions
    private func runTransformation() {
        Task {
            switch mode {
            case .rewriteList:
                await manager.rewriteDescriptionAsList(initialDescription)
            case .refine:
                await manager.refineDescription(initialDescription)
            case .summarise:
                await manager.summarizeDescription(initialDescription)
            case .custom:
                if !customPromptInput.isEmpty {
                    await manager.processCustomPrompt(initialDescription, customPrompt: customPromptInput)
                }
            default:
                break
            }
        }
    }
    
    private func runCustomTransformation() {
        runTransformation()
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
