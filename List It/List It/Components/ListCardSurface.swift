//
//  ListCardSurface.swift
//  List It
//
//  Created by Abdul Moiz on 16/11/2026.
//

import Foundation
import SwiftUI

struct ListCardSurface<S: Shape>: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    let shape: S
    let color: Color
    
    func body(content: Content) -> some View {
        content
            .background(
                shape.fill(
                    colorScheme == .dark
                        ? Color(.secondarySystemGroupedBackground)
                        : Color.white
                )
            )
            .overlay {
                shape.stroke(
                    color.opacity(colorScheme == .dark ? 0.30 : 0.25),
                    lineWidth: 1.6
                )
            }
            .clipShape(shape)
            .shadow(
                color: .black.opacity(colorScheme == .dark ? 0.30 : 0.10),
                radius: 6,
                x: 0,
                y: 2
            )
    }
}

extension View {
    func listCardSurface<S: Shape>(_ shape: S, color: Color) -> some View {
        modifier(ListCardSurface(shape: shape, color: color))
    }
}
