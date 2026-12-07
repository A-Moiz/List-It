//
//  SettingsView.swift
//  List It
//
//  Created by Abdul Moiz on 04/01/2026.
//

import SwiftUI

struct SettingsView: View {
    @Environment(Supabase.self) var db
    @Environment(\.dismiss) var dismiss
    @State private var showCustomStyleView: Bool = false
    @State private var showEditNameView: Bool = false
    @State private var showActivityView: Bool = false
    @State private var showAppearanceView: Bool = false
    @AppStorage("appAppearance") private var appearance: AppAppearance = .device
    
    var body: some View {
        NavigationStack {
            SwiftUI.List {
                Section {
                    ProfileSection()
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
                
                ActionButtonsView(
                    showAppearanceView: $showAppearanceView,
                    showCustomStyleView: $showCustomStyleView,
                    showEditNameView: $showEditNameView,
                    showActivityView: $showActivityView
                )
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(appearance.backgroundColor ?? Color(.systemGroupedBackground))
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                    }
                }
            }
            .sheet(isPresented: $showAppearanceView) {
                ChangeAppearanceView()
                    .interactiveDismissDisabled()
            }
            .sheet(isPresented: $showCustomStyleView) {
                CustomStyleView()
                    .presentationDetents([.medium])
                    .interactiveDismissDisabled()
            }
            .sheet(isPresented: $showEditNameView) {
                EditNameView()
                    .presentationDetents([.medium])
                    .interactiveDismissDisabled()
            }
            .sheet(isPresented: $showActivityView) {
                ActivityView()
                    .presentationDetents([.medium, .large])
            }
        }
    }
}

// MARK: - Settings Profile section
struct ProfileSection: View {
    @Environment(Supabase.self) var db
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "person.circle.fill")
                .font(.system(size: 54))
                .foregroundStyle(.secondary)
            
            if let user = db.currentUser, let createdAt = user.createdAt {
                VStack(alignment: .leading, spacing: 4) {
                    Text(user.name)
                        .font(.title3)
                        .bold()
                    
                    Text("Joined: \(db.formattedDate(createdAt))")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Settings action button views
struct SettingsButtonView: View {
    let image: String
    let text: String
    var accentColor: Color = .secondary
    
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: image)
                .font(.body)
                .imageScale(.medium)
                .fontWeight(.medium)
                .frame(width: 24, alignment: .center)
                .foregroundStyle(accentColor)
            
            Text(text)
                .font(.body)
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption2.bold())
                .foregroundColor(Color(.tertiaryLabel))
        }
        .contentShape(Rectangle())
    }
}

// MARK: - All buttons view
struct ActionButtonsView: View {
    @Binding var showAppearanceView: Bool
    @Binding var showCustomStyleView: Bool
    @Binding var showEditNameView: Bool
    @Binding var showActivityView: Bool
    
    @Environment(Supabase.self) var db
    @State private var showAlert: Bool = false
    @State private var alertMode: AlertMode = .error
    
    private var alertTitle: String {
        alertMode == .delete ? "Delete Account?" : db.alertTitle
    }
    
    private var alertMessage: String {
        alertMode == .delete ? "This action cannot be undone." : db.alertMessage
    }
    
    var body: some View {
        Section("Preferences") {
            Button { showAppearanceView = true } label: {
                SettingsButtonView(image: "paintpalette", text: "Change Appearance")
            }
            Button { showCustomStyleView = true } label: {
                SettingsButtonView(image: "sidebar.leading", text: "Select List & Collection Style")
            }
            Button { showEditNameView = true } label: {
                SettingsButtonView(image: "textformat", text: "Edit Profile Name")
            }
            Button { showActivityView = true } label: {
                SettingsButtonView(image: "chart.bar", text: "View Personal Activity")
            }
        }
        .foregroundStyle(.primary)
        
        Section("Resources") {
            if let webURL = URL(string: "https://netlify.app") {
                Link(destination: webURL) {
                    SettingsButtonView(image: "safari", text: "View Website", accentColor: .indigo)
                }
            }
            if let feedbackURL = URL(string: "https://forms.gle") {
                Link(destination: feedbackURL) {
                    SettingsButtonView(image: "envelope.open", text: "Request Feature or Feedback", accentColor: .indigo)
                }
            }
        }
        
        Section("Account Operations") {
            Button {
                Task { await db.signOutUser() }
            } label: {
                SettingsButtonView(image: "arrow.uturn.left", text: "Sign Out", accentColor: .secondary)
            }
            
            Button(role: .destructive) {
                alertMode = .delete
                showAlert = true
            } label: {
                SettingsButtonView(image: "trash", text: "Delete Account", accentColor: .red)
            }
        }
        .alert(alertTitle, isPresented: $showAlert) {
            if alertMode == .delete {
                Button("Delete", role: .destructive) { deleteAccount() }
                Button("Cancel", role: .cancel) { }
            } else {
                Button("OK", role: .cancel) { }
            }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func deleteAccount() {
        Task {
            let success = await db.deleteAccount()
            if !success {
                await MainActor.run {
                    alertMode = .error
                    showAlert = true
                }
            }
        }
    }
}

#Preview {
    SettingsView()
        .environment(Supabase())
}
