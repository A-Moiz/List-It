//
//  TaskInfoView.swift
//  List It
//
//  Created by Abdul Moiz on 05/10/2026.
//

import SwiftUI
import MarkdownUI

struct InfoView: View {
    @Environment(\.dismiss) var dismiss
    @AppStorage("appAppearance") private var appearance: AppAppearance = .device
    private let taskColours: [(color: Color, label: String, description: String)] = [
        (.red, "Overdue", "The Task has a due date that has already passed."),
        (.orange, "Flagged", "The Task is pinned and has an upcoming due date."),
        (.yellow, "Pinned", "The Task is pinned, with no due date set."),
        (.cyan, "Normal", "No due date, and not pinned.")
    ]
    private let markdownExamples: [String] = [
        "**bold**",
        "*italic*",
        "# Heading",
        "- Milk\n- Eggs",
        "1. First\n2. Second",
        "[Example](https://example.com)"
    ]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    taskColoursSection
                    
                    Divider()
                    
                    markdownSection
                }
                .padding(20)
            }
            .navigationTitle("Information")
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
            .background(appearance.backgroundColor ?? Color(.systemGroupedBackground))
        }
    }
    
    // MARK: - Section header
    // Each topic is one of these, so adding another later means adding one more
    // section to the VStack above.
    private func sectionHeader(_ title: String, icon: String, intro: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundStyle(Color.orange)
                
                Text(title)
                    .font(.headline)
            }
            
            Text(intro)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
    
    // MARK: - Task colours
    private var taskColoursSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(
                "Task colours",
                icon: "checklist",
                intro: "The coloured bar on each Task shows its status at a glance."
            )
            
            VStack(spacing: 0) {
                ForEach(taskColours.indices, id: \.self) { index in
                    infoRow(
                        color: taskColours[index].color,
                        label: taskColours[index].label,
                        description: taskColours[index].description
                    )
                    
                    if index < taskColours.count - 1 {
                        Divider()
                    }
                }
            }
        }
    }
    
    private func infoRow(color: Color, label: String, description: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            RoundedRectangle(cornerRadius: 2)
                .fill(color)
                .frame(width: 3, height: 36)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
        }
        .padding(.vertical, 10)
    }
    
    // MARK: - Markdown
    private var markdownSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(
                "Formatting with Markdown",
                icon: "textformat",
                intro: "Markdown lets you format a description by typing a few symbols around your words."
            )
            
            VStack(alignment: .leading, spacing: 6) {
                Text("**1.** Type the symbols in a Task or Note description.")
                Text("**2.** Tap **Preview** above the description to see it formatted.")
                Text("**3.** Tap **Edit** to carry on typing.")
            }
            .font(.subheadline)
            
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 12) {
                    Text("You type")
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text("You see")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.bottom, 6)
                
                Divider()
                
                ForEach(markdownExamples.indices, id: \.self) { index in
                    markdownRow(markdownExamples[index])
                    
                    if index < markdownExamples.count - 1 {
                        Divider()
                    }
                }
            }
        }
    }
    
    private func markdownRow(_ typed: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(typed)
                .font(.system(.footnote, design: .monospaced))
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(Color.primary.opacity(0.06))
                )
            
            Markdown(typed)
                .markdownTextStyle(\.text) {
                    FontSize(13)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 6)
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    InfoView()
}
