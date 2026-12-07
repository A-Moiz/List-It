//
//  LedgerStrip.swift
//  List It
//
//  Created by Abdul Moiz on 16/11/2026.
//

import SwiftUI

struct LedgerStrip<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    let color: Color
    let content: Content
    
    init(color: Color, @ViewBuilder content: () -> Content) {
        self.color = color
        self.content = content()
    }
    
    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(color.opacity(colorScheme == .dark ? 0.18 : 0.12))
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(color.opacity(0.22))
                    .frame(height: 1)
            }
    }
}
