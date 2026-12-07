//
//  CalendarEventEditView.swift
//  List It
//
//  Created by Abdul Moiz on 28/10/2026.
//

import SwiftUI
import EventKit
import EventKitUI

struct CalendarEventEditView: UIViewControllerRepresentable {
    @Environment(\.dismiss) var dismiss
    let title: String
    let notes: String
    
    func makeUIViewController(context: Context) -> EKEventEditViewController {
        let eventStore = EKEventStore()
        let controller = EKEventEditViewController()
        controller.eventStore = eventStore
        controller.editViewDelegate = context.coordinator
        
        // Pre-populate the event details
        let newEvent = EKEvent(eventStore: eventStore)
        newEvent.title = title
        newEvent.notes = notes
        controller.event = newEvent
        
        return controller
    }
    
    func updateUIViewController(_ uiViewController: EKEventEditViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, EKEventEditViewDelegate {
        let parent: CalendarEventEditView
        
        init(_ parent: CalendarEventEditView) {
            self.parent = parent
        }
        
        func eventEditViewController(_ controller: EKEventEditViewController, didCompleteWith action: EKEventEditViewAction) {
            parent.dismiss()
        }
    }
}
