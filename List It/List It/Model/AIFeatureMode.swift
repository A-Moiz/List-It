//
//  AIFeatureMode.swift
//  List It
//
//  Created by Abdul Moiz on 28/10/2026.
//

import Foundation

enum AIFeatureMode: String, CaseIterable, Identifiable {
    // Task AI Features
    case breakdown = "Quick Breakdown"
    case planner = "Deep Planner"
    case rewriteList = "Format as List"
    case refine = "Refine & Polish"
    
    // Note Creation AI Features
    case noteOutline = "Generate Outline"
    case noteTemplate = "Smart Template"
    case noteBrainstorm = "Brainstorm"
    case summarise = "Summarise"
    
    case custom = "Custom Prompt"
    
    var id: String { self.rawValue }
    
    var icon: String {
        switch self {
        case .breakdown: return "list.bullet.indent"
        case .planner: return "calendar"
        case .rewriteList: return "list.bullet"
        case .refine: return "sparkles"
        case .noteOutline: return "list.bullet.rectangle"
        case .noteTemplate: return "doc.text"
        case .noteBrainstorm: return "lightbulb"
        case .summarise: return "text.page.badge.magnifyingglass"
        case .custom: return "text.bubble"
        }
    }
}
