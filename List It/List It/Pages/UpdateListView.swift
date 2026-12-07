//
//  UpdateListView.swift
//  List It
//
//  Created by Abdul Moiz on 07/01/2026.
//

import SwiftUI

struct UpdateListView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(Supabase.self) var db
    var list: List
    @State var editedName: String = ""
    @State var editedHex: String = ""
    @State private var showAlert: Bool = false
    @State private var alertMode: AlertMode = .error
    private var alertTitle: String {
        alertMode == .delete ? "Delete Note?" : db.alertTitle
    }
    private var alertMessage: String {
        alertMode == .delete ? "This action cannot be undone." : db.alertMessage
    }
    @AppStorage("appAppearance") private var appearance: AppAppearance = .device
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    TextField("List name", text: $editedName)
                        .font(.title3.weight(.semibold))
                    
                    Divider()
                    
                    ColorInputView(selectedColorHex: $editedHex)
                }
                .padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Update List")
            .navigationBarTitleDisplayMode(.inline)
            .background(list.bgColor.opacity(0.08))
            .onAppear {
                editedName = list.listName
                editedHex = list.bgColorHex
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        saveChanges()
                    } label: {
                        Text("Update")
                    }
                    .fontWeight(.bold)
                }
            }
            .alert(alertTitle, isPresented: $showAlert) {
                if alertMode == .error {
                    Button("OK", role: .cancel) {}
                }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    // MARK: - Save changes
    func saveChanges() {
        guard !editedName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            db.setError(title: "Required", message: "Your List must have a name.")
            alertMode = .error
            showAlert = true
            return
        }
        
        Task {
            let success = await db.updateList(list: list, name: editedName, hex: editedHex)
            
            if success {
                await MainActor.run {
                    dismiss()
                }
            } else {
                await MainActor.run {
                    alertMode = .error
                    showAlert = true
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var list: List = List(id: "", createdAt: Date(), listIcon: "checklist", listName: "Test List", isDefault: false, bgColorHex: "#007AFF", userId: "", isPinned: false)
    UpdateListView(list: list)
        .environment(Supabase())
}
