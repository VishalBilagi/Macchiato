//
//  MacchiatoTests.swift
//  MacchiatoTests
//
//  Created by Vishal Bilagi on 1/19/26.
//

import Testing
import Foundation
@testable import Macchiato

struct MacchiatoTests {
    
    // MARK: - Task Creation Tests
    
    @Test func taskCreation() async throws {
        let task = Task(title: "Buy groceries")
        
        #expect(task.title == "Buy groceries")
        #expect(task.isCompleted == false)
        #expect(task.completedAt == nil)
        #expect(task.archivedAt == nil)
        #expect(task.id != UUID())  // Has a valid UUID
    }
    
    @Test func taskWithEmptyTitle() async throws {
        let task = Task(title: "")
        
        #expect(task.title == "")
        #expect(task.isCompleted == false)
    }
    
    @Test func taskWithLongTitle() async throws {
        let longTitle = String(repeating: "a", count: 200)
        let task = Task(title: longTitle)
        
        #expect(task.title.count == 200)
    }
    
    // MARK: - Task Completion Tests
    
    @Test func taskCompletion() async throws {
        let task = Task(title: "Test task")
        
        task.isCompleted = true
        task.completedAt = Date()
        
        #expect(task.isCompleted == true)
        #expect(task.completedAt != nil)
        #expect(task.isActive == true)  // Not archived yet
    }
    
    @Test func taskArchival() async throws {
        let task = Task(title: "Test task")
        
        task.isCompleted = true
        task.completedAt = Date()
        task.archivedAt = Date()
        
        #expect(task.isArchived == true)
        #expect(task.isActive == false)
    }
    
    // MARK: - Computed Properties Tests
    
    @Test func isActiveProperty() async throws {
        let task = Task(title: "Active task")
        
        #expect(task.isActive == true)
        
        task.archivedAt = Date()
        
        #expect(task.isActive == false)
    }
    
    @Test func isArchivedProperty() async throws {
        let task = Task(title: "Test task")
        
        #expect(task.isArchived == false)
        
        task.archivedAt = Date()
        
        #expect(task.isArchived == true)
    }
    
    // MARK: - Task ID Uniqueness
    
    @Test func taskIdsAreUnique() async throws {
        let task1 = Task(title: "Task 1")
        let task2 = Task(title: "Task 2")
        
        #expect(task1.id != task2.id)
    }
    
    @Test func taskCreatedAtIsSet() async throws {
        let beforeCreation = Date()
        let task = Task(title: "Test task")
        let afterCreation = Date()
        
        #expect(task.createdAt >= beforeCreation)
        #expect(task.createdAt <= afterCreation)
    }
}
