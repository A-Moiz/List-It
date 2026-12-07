//
//  DescriptionModeSwitcher.swift
//  List It
//
//  Created by Abdul Moiz on 30/10/2026.
//

import SwiftUI

struct DescriptionModeSwitcher: View {
    @Binding var isPreview: Bool
    var accent: Color = Color.orange
    
    var body: some View {
        HStack(spacing: 20) {
            tab("Edit", selected: !isPreview) {
                isPreview = false
            }
            
            tab("Markdown Preview", selected: isPreview) {
                isPreview = true
            }
        }
    }
    
    private func tab(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            withAnimation(.easeOut(duration: 0.15)) {
                action()
            }
        } label: {
            VStack(spacing: 6) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(selected ? .semibold : .regular)
                    .foregroundStyle(selected ? Color.primary : Color.secondary)
                
                Rectangle()
                    .fill(selected ? accent : Color.clear)
                    .frame(height: 2)
            }
        }
        .buttonStyle(.plain)
    }
}
