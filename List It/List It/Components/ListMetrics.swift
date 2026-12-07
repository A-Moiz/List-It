//
//  ListMetrics.swift
//  List It
//
//  Created by Abdul Moiz on 16/11/2026.
//

import Foundation

struct ListMetrics {
    let collections: Int
    let notes: Int
    let tasks: Int
    let done: Int
    
    init(list: List, collections: [Collection], tasks: [ToDoTask], notes: [Note]) {
        self.collections = collections.filter { $0.listID == list.id }.count
        self.notes = notes.filter { $0.listID == list.id && !$0.isDeleted }.count
        
        let listTasks = tasks.filter { $0.listID == list.id && !$0.isDeleted }
        self.tasks = listTasks.count
        self.done = listTasks.filter { $0.isCompleted }.count
    }
    
    var fraction: Double {
        tasks > 0 ? Double(done) / Double(tasks) : 0
    }
    
    var summary: String {
        let collectionText = "\(collections) \(collections == 1 ? "Collection" : "Collections")"
        let noteText = "\(notes) \(notes == 1 ? "Note" : "Notes")"
        return "\(collectionText) · \(noteText)"
    }
}
