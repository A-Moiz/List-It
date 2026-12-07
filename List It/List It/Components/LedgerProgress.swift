//
//  LedgerProgress.swift
//  List It
//
//  Created by Abdul Moiz on 16/11/2026.
//

import Foundation
import SwiftUI

struct LedgerProgress: View {
    let fraction: Double
    let color: Color
    
    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(color.opacity(0.22))
                
                Capsule()
                    .fill(color)
                    .frame(width: proxy.size.width * min(max(fraction, 0), 1))
            }
        }
        .frame(height: 5)
        .accessibilityHidden(true)
    }
}
