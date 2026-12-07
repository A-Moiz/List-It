//
//  ListCardTitle.swift
//  List It
//
//  Created by Abdul Moiz on 16/11/2026.
//

import Foundation
import SwiftUI

struct ListCardTitle: View {
    let name: String
    var compact: Bool = false
    
    var body: some View {
        Text(name)
            .font(.system(size: compact ? 14 : 15, weight: .semibold))
            .foregroundStyle(.primary)
            .lineLimit(compact ? 1 : 2)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
