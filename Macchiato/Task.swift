//
//  Task.swift
//  Macchiato
//
//  Created by Vishal Bilagi on 1/19/26.
//

import Foundation
import SwiftData

@Model
final class Task {
    var id: UUID
    var title: String
    var isCompleted: Bool
    var completedAt: Date?
    var archivedAt: Date?
    var createdAt: Date
    
    init(title: String) {
        self.id = UUID()
        self.title = title
        self.isCompleted = false
        self.completedAt = nil
        self.archivedAt = nil
        self.createdAt = Date()
    }
    
    /// Whether this task is actively visible (not yet archived)
    var isActive: Bool {
        archivedAt == nil
    }
    
    /// Whether this task is in the archive
    var isArchived: Bool {
        archivedAt != nil
    }
}
