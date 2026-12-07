//
//  ListStyleView.swift
//  List It
//
//  Created by Abdul Moiz on 01/10/2026.
//

import SwiftUI

enum ListDisplayStyle: String, CaseIterable {
    case card
    case list
}

extension ListDisplayStyle: RawRepresentable {}

enum CollectionDisplayStyle: String, CaseIterable {
    case expandable
    case carousel
}

struct CustomStyleView: View {
    @Environment(Supabase.self) var db
    @Environment(\.dismiss) var dismiss
    @AppStorage("appAppearance") private var appearance: AppAppearance = .device
    @AppStorage("listDisplayStyle") private var displayStyle: ListDisplayStyle = .card
    @AppStorage("collectionDisplayStyle") private var collectionStyle: CollectionDisplayStyle = .expandable
    @State private var selectedStyle: ListDisplayStyle = .card
    @State private var selectedCollectionStyle: CollectionDisplayStyle = .expandable
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    listsSection
                    
                    Divider()
                    
                    collectionsSection
                }
                .padding(20)
            }
            .background(appearance.backgroundColor ?? Color(.systemGroupedBackground))
            .navigationTitle("Display Style")
            .toolbarTitleDisplayMode(.inline)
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
                        updateStyles()
                    } label: {
                        Text("Save")
                    }
                }
            }
            .onAppear {
                selectedStyle = displayStyle
                selectedCollectionStyle = collectionStyle
            }
        }
    }
    
    // MARK: - Section header
    private func sectionHeader(_ title: String, intro: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.headline)
            
            Text(intro)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
    
    // MARK: - Lists
    private var listsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Lists", intro: "How your Lists appear on the home screen.")
            
            StyleOptionRow(
                title: "Card",
                subtitle: "Compact tiles in a grid",
                isSelected: selectedStyle == .card,
                action: { selectedStyle = .card }
            ) {
                HStack(spacing: 3) {
                    RoundedRectangle(cornerRadius: 3)
                    RoundedRectangle(cornerRadius: 3)
                }
            }
            
            StyleOptionRow(
                title: "List",
                subtitle: "Full-width rows you can swipe",
                isSelected: selectedStyle == .list,
                action: { selectedStyle = .list }
            ) {
                VStack(spacing: 3) {
                    RoundedRectangle(cornerRadius: 3)
                    RoundedRectangle(cornerRadius: 3)
                }
            }
        }
    }
    
    // MARK: - Collections
    private var collectionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Collections", intro: "How the Collections inside a List appear.")
            
            StyleOptionRow(
                title: "Expandable",
                subtitle: "A scrolling list. Tap a Collection to open its Tasks and Notes",
                isSelected: selectedCollectionStyle == .expandable,
                action: { selectedCollectionStyle = .expandable }
            ) {
                VStack(spacing: 3) {
                    RoundedRectangle(cornerRadius: 3)
                        .frame(height: 12)
                    RoundedRectangle(cornerRadius: 3)
                }
            }
            
            StyleOptionRow(
                title: "Carousel",
                subtitle: "One Collection at a time. Swipe sideways to see the rest",
                isSelected: selectedCollectionStyle == .carousel,
                action: { selectedCollectionStyle = .carousel }
            ) {
                HStack(spacing: 3) {
                    RoundedRectangle(cornerRadius: 3)
                        .frame(width: 6, height: 26)
                    RoundedRectangle(cornerRadius: 3)
                    RoundedRectangle(cornerRadius: 3)
                        .frame(width: 6, height: 26)
                }
            }
        }
    }
    
    // MARK: - Save to AppStorage
    private func updateStyles() {
        displayStyle = selectedStyle
        collectionStyle = selectedCollectionStyle
        dismiss()
    }
}

// MARK: - Option row
private struct StyleOptionRow<Preview: View>: View {
    let title: String
    let subtitle: String
    let isSelected: Bool
    let action: () -> Void
    let preview: Preview
    
    init(
        title: String,
        subtitle: String,
        isSelected: Bool,
        action: @escaping () -> Void,
        @ViewBuilder preview: () -> Preview
    ) {
        self.title = title
        self.subtitle = subtitle
        self.isSelected = isSelected
        self.action = action
        self.preview = preview()
    }
    
    var body: some View {
        Button {
            withAnimation(.easeOut(duration: 0.15)) {
                action()
            }
        } label: {
            HStack(spacing: 14) {
                preview
                    .foregroundStyle(.secondary.opacity(0.4))
                    .frame(width: 40, height: 40)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.body)
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)
                    
                    Text(subtitle)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? Color.orange : .secondary)
                    .font(.system(size: 20))
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isSelected ? Color.orange.opacity(0.08) : Color(uiColor: .secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(isSelected ? Color.orange : .clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    CustomStyleView()
        .environment(Supabase())
}
