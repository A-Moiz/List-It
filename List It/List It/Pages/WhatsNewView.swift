//
//  WhatsNewView.swift
//  List It
//
//  Created by Abdul Moiz on 01/10/2026.
//

import SwiftUI

struct WhatsNewView: View {
    @Environment(\.dismiss) var dismiss
    @AppStorage("appAppearance") private var appearance: AppAppearance = .device
    private let features: [WhatsNewFeature] = [
        WhatsNewFeature(
            icon: "apple.intelligence",
            title: "AI Features",
            description: "Supercharge your workflow with intelligent suggestions and smart tools. Requires iPhone 15 Pro or later with iOS 18.1 or later."
        ),
        WhatsNewFeature(
            icon: "list.bullet.rectangle",
            title: "Refreshed Lists",
            description: "Enjoy a cleaner, more modern design for all your Lists, making it easier to stay organized at a glance."
        ),
        WhatsNewFeature(
            icon: "folder.badge.gearshape",
            title: "Updated Collections & New View",
            description: "Collections feature a fresh new look along with a brand-new viewing style to browse your items your way."
        ),
        WhatsNewFeature(
            icon: "text.alignleft",
            title: "Markdown Support",
            description: "Format your task and note descriptions with Markdown for bold text, headers, lists, and more."
        ),
        WhatsNewFeature(
            icon: "calendar.badge.plus",
            title: "Add Tasks to Calendar",
            description: "Send any task straight to your calendar so your schedule and to-dos stay effortlessly in sync."
        ),
        WhatsNewFeature(
            icon: "square.and.arrow.up",
            title: "Share Notes",
            description: "Easily export and share your notes with friends, family, or colleagues right from the note view."
        ),
        WhatsNewFeature(
            icon: "sparkles",
            title: "Overall UI Improvements",
            description: "Experience smoother animations, refined layouts, and subtle visual polish across the entire app."
        )
    ]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                Text("Here's what's changed in this update")
                    .foregroundStyle(.secondary)
                    .padding()
                Divider()
                    .padding()
                VStack(alignment: .leading, spacing: 20) {
                    ForEach(features) { feature in
                        featureRow(feature)
                        Divider()
                    }
                }
                .padding(.horizontal)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                    }
                }
            }
            .navigationTitle("What's new")
            .navigationBarTitleDisplayMode(.inline)
            .background(appearance.backgroundColor ?? Color(.systemGroupedBackground))
        }
    }
    
    // MARK: - Feature row
    private func featureRow(_ feature: WhatsNewFeature) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: feature.icon)
                .font(.title2)
                .foregroundStyle(Color.orange)
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(feature.title)
                    .font(.headline)
                Text(feature.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    WhatsNewView()
}
