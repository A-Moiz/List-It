//
//  AIComponents.swift
//  List It
//
//  Created by Abdul Moiz on 30/10/2026.
//

import SwiftUI
import MarkdownUI

// MARK: - Card
struct AICard<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
    }
    
    var body: some View {
        content
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                shape.fill(
                    colorScheme == .dark
                        ? Color(.secondarySystemGroupedBackground)
                        : Color.white
                )
            )
            .overlay {
                shape.strokeBorder(
                    Color.primary.opacity(colorScheme == .dark ? 0.12 : 0.08),
                    lineWidth: 0.8
                )
            }
    }
}

// MARK: - Prompt input
@available(iOS 26.0, *)
struct AIPromptInput: View {
    let heading: String
    let placeholder: String
    @Binding var text: String
    let buttonTitle: String
    let busyTitle: String
    let isBusy: Bool
    let action: () -> Void
    
    private var isEmpty: Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(heading)
                .font(.subheadline.weight(.semibold))
            
            AICard {
                TextField(placeholder, text: $text, axis: .vertical)
                    .lineLimit(3...6)
            }
            
            Button(action: action) {
                HStack(spacing: 8) {
                    if isBusy {
                        ProgressView()
                            .tint(.white)
                        Text(busyTitle)
                    } else {
                        Image(systemName: "sparkles")
                        Text(buttonTitle)
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.orange)
            .controlSize(.large)
            .disabled(isEmpty || isBusy)
        }
    }
}

// MARK: - Output
@available(iOS 26.0, *)
struct AIOutputSection: View {
    let manager: FoundationModelManager
    var loadingText: String? = nil
    var applyTitle: String? = nil
    var onApply: (() -> Void)? = nil
    let onRegenerate: () -> Void
    
    @State private var didCopy: Bool = false
    
    var body: some View {
        if manager.isGenerating {
            if let loadingText {
                HStack(spacing: 10) {
                    ProgressView()
                    Text(loadingText)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
            }
        } else if let error = manager.errorMessage {
            Text(error)
                .font(.subheadline)
                .foregroundStyle(.red)
        } else if !manager.aiResponse.isEmpty {
            result
        }
    }
    
    private var result: some View {
        VStack(alignment: .leading, spacing: 14) {
            AICard {
                Markdown(manager.aiResponse)
                    .textSelection(.enabled)
            }
            
            if let applyTitle, let onApply {
                Button(action: onApply) {
                    Label(applyTitle, systemImage: "arrow.down.doc")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.orange)
                .controlSize(.large)
            }
            
            HStack(spacing: 10) {
                Button(action: copy) {
                    Label(didCopy ? "Copied" : "Copy", systemImage: didCopy ? "checkmark" : "document.on.document")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(didCopy ? Color.green : Color.orange)
                
                Button {
                    didCopy = false
                    onRegenerate()
                } label: {
                    Label("Regenerate", systemImage: "arrow.clockwise")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(Color.orange)
            }
        }
    }
    
    private func copy() {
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

// MARK: - Markdown stripping
extension String {
    func strippingMarkdown() -> String {
        var cleanedText = self

        cleanedText = cleanedText.replacingOccurrences(
            of: #"(?m)^[ \t]*#{1,6}[ \t]*"#,
            with: "",
            options: .regularExpression
        )
        
        cleanedText = cleanedText.replacingOccurrences(
            of: #"\*{1,2}|_{1,2}"#,
            with: "",
            options: .regularExpression
        )
        
        cleanedText = cleanedText.replacingOccurrences(
            of: #"`"#,
            with: ""
        )
        
        return cleanedText
    }
}
