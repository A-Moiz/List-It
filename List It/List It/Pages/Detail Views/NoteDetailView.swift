//
//  NoteDetailView.swift
//  List It
//
//  Created by Abdul Moiz on 07/01/2026.
//

import SwiftUI
import MarkdownUI

struct NoteDetailView: View {
    @Environment(Supabase.self) var db
    @Environment(\.dismiss) var dismiss
    var note: Note
    @State private var editedTitle: String = ""
    @State private var editedDescription: String = ""
    @State private var editedHex: String = ""
    @State private var isPinned: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertMode: AlertMode = .error
    @State private var isMarkdownPreviewEnabled: Bool = false
    @State private var activeAIMode: AIFeatureMode? = nil
    private var shareText: String {
        "\(note.title)\n\n\(note.description ?? "")"
    }
    private var collection: Collection? {
        db.collections.first(where: { $0.id == note.collectionID })
    }
    private var alertTitle: String {
        alertMode == .delete ? "Delete Note?" : db.alertTitle
    }
    private var alertMessage: String {
        alertMode == .delete ? "This action cannot be undone." : db.alertMessage
    }
    
    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        TextField("Note title", text: $editedTitle)
                            .font(.title3.weight(.semibold))
                        
                        Divider()
                        
                        VStack(alignment: .leading, spacing: 8) {
                            DescriptionModeSwitcher(
                                isPreview: $isMarkdownPreviewEnabled,
                                accent: Color.orange
                            )
                            
                            if isMarkdownPreviewEnabled {
                                markdownPreviewView
                            } else {
                                descriptionField
                            }
                            
                            if #available(iOS 26.0, *) {
                                AIMenuView(activeAIMode: $activeAIMode, editedDescription: $editedDescription)
                                    .frame(maxWidth: .infinity, alignment: .trailing)
                            }
                        }
                        
                        Divider()
                        
                        ColorInputView(selectedColorHex: $editedHex)
                        
                        Divider()
                        
                        actionsRow
                    }
                    .padding(20)
                    .frame(minHeight: proxy.size.height)
                }
                .scrollDismissesKeyboard(.interactively)
                .scrollBounceBehavior(.basedOnSize)
            }
            .navigationTitle("Note Details")
            .toolbarTitleDisplayMode(.inline)
            .background(Color(hex: editedHex).opacity(0.08))
            .onAppear {
                editedTitle = note.title
                editedDescription = note.description ?? ""
                editedHex = note.bgColorHex
                isPinned = note.isPinned
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveChanges() }
                        .fontWeight(.bold)
                }
            }
            .alert(alertTitle, isPresented: $showAlert) {
                if alertMode == .delete {
                    Button("Delete", role: .destructive) { performDelete() }
                    Button("Cancel", role: .cancel) { }
                } else {
                    Button("OK", role: .cancel) { }
                }
            } message: {
                Text(alertMessage)
            }
            .sheet(item: $activeAIMode) { mode in
                if #available(iOS 26.0, *) {
                    DescriptionTransformView(
                        initialDescription: editedDescription,
                        mode: mode,
                        onApply: { newText in
                            editedDescription = newText
                        }
                    )
                    .presentationDetents([.medium, .large])
                }
            }
        }
    }
    
    private var descriptionToolbar: some View {
        HStack {
            DescriptionModeSwitcher(
                isPreview: $isMarkdownPreviewEnabled,
                accent: collection?.bgColor ?? Color.orange
            )
            
            Spacer()
            
            if #available(iOS 26.0, *) {
                AIMenuView(activeAIMode: $activeAIMode, editedDescription: $editedDescription)
            }
        }
    }
    
    // MARK: - Markdown section
    private var markdownPreviewView: some View {
        Group {
            if editedDescription.isEmpty {
                Text("Nothing to preview")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
            } else {
                Markdown(editedDescription)
                    .markdownTextStyle(\.text) {
                        FontSize(13)
                    }
            }
        }
        .frame(maxWidth: .infinity, minHeight: 100, maxHeight: .infinity, alignment: .topLeading)
        .padding(.top, 8)
        .padding(.leading, 5)
    }
    
    // MARK: - Description
    private var descriptionField: some View {
        ZStack(alignment: .topLeading) {
            if editedDescription.isEmpty {
                Text("Add a description")
                    .foregroundStyle(.secondary)
                    .padding(.top, 8)
                    .padding(.leading, 5)
                    .allowsHitTesting(false)
                    .font(.system(size: 13))
            }
            
            Text(editedDescription.isEmpty ? " " : editedDescription)
                .padding(.top, 8)
                .padding(.leading, 5)
                .opacity(0)
                .font(.system(size: 13))
            
            TextEditor(text: $editedDescription)
                .scrollContentBackground(.hidden)
                .font(.system(size: 13))
        }
        .frame(minHeight: 100, maxHeight: .infinity)
    }
    
    // MARK: - Actions
    private var actionsRow: some View {
        HStack(spacing: 10) {
            Button {
                withAnimation {
                    isPinned.toggle()
                }
            } label: {
                Label(isPinned ? "Unpin" : "Pin", systemImage: isPinned ? "pin.fill" : "pin")
                    .symbolEffect(.bounce, value: isPinned)
                    .font(.subheadline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .tint(.orange)
            
            Button {
                alertMode = .delete
                showAlert = true
            } label: {
                Label("Delete", systemImage: "trash")
                    .font(.subheadline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .tint(.red)
            
            ShareLink(
                item: shareText,
                subject: Text(editedTitle),
                preview: SharePreview(editedTitle.isEmpty ? "Note" : editedTitle)
            ) {
                Label("Share", systemImage: "square.and.arrow.up")
                    .font(.subheadline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .tint(.blue)
        }
    }
    
    // MARK: - Save changes
    func saveChanges() {
        guard !editedTitle.trimmingCharacters(in: .whitespaces).isEmpty else {
            db.setError(title: "Required", message: "Your note must have a title.")
            alertMode = .error
            showAlert = true
            return
        }
        
        Task {
            let success = await db.updateNote(
                note: note,
                title: editedTitle,
                description: editedDescription,
                hex: editedHex,
                isPinned: isPinned
            )
            
            if success {
                await MainActor.run { dismiss() }
            } else {
                await MainActor.run {
                    alertMode = .error
                    showAlert = true
                }
            }
        }
    }
    
    // MARK: - Delete note
    func performDelete() {
        Task {
            let success = await db.deleteNote(note: note)
            if success {
                await MainActor.run { dismiss() }
            } else {
                await MainActor.run {
                    alertMode = .error
                    showAlert = true
                }
            }
        }
    }
}
