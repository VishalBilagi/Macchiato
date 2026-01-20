//
//  MacchiatoApp.swift
//  Macchiato
//
//  Created by Vishal Bilagi on 1/19/26.
//

import SwiftUI
import SwiftData
import AppKit

@main
struct MacchiatoApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Task.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
    
    init() {
        AppDelegate.sharedModelContainer = sharedModelContainer
    }
}

class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate, NSTextFieldDelegate {
    static var sharedModelContainer: ModelContainer?
    
    private var statusItem: NSStatusItem!
    private var menu: NSMenu!
    private var inputTextField: NSTextField?
    private var inputMenuItem: NSMenuItem?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        setupMenu()
        setupStatusItem()
    }
    
    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "pencil.and.list.clipboard", accessibilityDescription: "Macchiato")
        }
        
        statusItem.menu = menu
    }
    
    private func setupMenu() {
        menu = NSMenu()
        menu.delegate = self
    }
    
    // MARK: - NSMenuDelegate
    
    func menuWillOpen(_ menu: NSMenu) {
        updateMenuItems()
        // Focus the text field after a tiny delay so the menu is fully shown
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            self?.inputTextField?.becomeFirstResponder()
            self?.inputTextField?.window?.makeFirstResponder(self?.inputTextField)
        }
    }
    
    func menuDidClose(_ menu: NSMenu) {
        // Clear the text field when menu closes
        inputTextField?.stringValue = ""
    }
    
    private func updateMenuItems() {
        menu.removeAllItems()
        
        guard let container = AppDelegate.sharedModelContainer else { return }
        
        // Add Task Input Field at the top
        let inputView = NSView(frame: NSRect(x: 0, y: 0, width: 250, height: 30))
        
        let textField = NSTextField(frame: NSRect(x: 10, y: 3, width: 230, height: 24))
        textField.placeholderString = "Just start typing and press Enter"
        textField.font = NSFont.systemFont(ofSize: 13)
        textField.bezelStyle = .roundedBezel
        textField.isEditable = true
        textField.isSelectable = true
        textField.isBordered = true
        textField.isBezeled = true
        textField.focusRingType = .exterior
        textField.delegate = self
        textField.target = self
        textField.action = #selector(textFieldAction(_:))
        inputTextField = textField
        
        inputView.addSubview(textField)
        
        let inputItem = NSMenuItem()
        inputItem.view = inputView
        inputMenuItem = inputItem
        menu.addItem(inputItem)
        
        menu.addItem(NSMenuItem.separator())
        
        // Fetch active tasks
        let context = ModelContext(container)
        let descriptor = FetchDescriptor<Task>(
            predicate: #Predicate { $0.archivedAt == nil },
            sortBy: [SortDescriptor(\.createdAt)]
        )
        
        do {
            let tasks = try context.fetch(descriptor)
            
            // Tasks section
            if tasks.isEmpty {
                let emptyItem = NSMenuItem(title: "No tasks yet", action: nil, keyEquivalent: "")
                emptyItem.isEnabled = false
                menu.addItem(emptyItem)
            } else {
                for (index, task) in tasks.prefix(10).enumerated() {
                    var displayTitle = task.title
                    let needsTruncation = displayTitle.count > 50
                    if needsTruncation {
                        displayTitle = String(displayTitle.prefix(47)) + "..."
                    }
                    
                    let prefix = task.isCompleted ? "✓" : "○"
                    let item = NSMenuItem(
                        title: "\(prefix)  \(displayTitle)",
                        action: task.isCompleted ? nil : #selector(completeTaskFromMenu(_:)),
                        keyEquivalent: index < 9 ? String(index + 1) : ""
                    )
                    item.target = self
                    item.representedObject = task.id
                    item.isEnabled = !task.isCompleted
                    
                    // Show full text as tooltip if truncated
                    if needsTruncation {
                        item.toolTip = task.title
                    }
                    
                    menu.addItem(item)
                }
                
                // Show more tasks in submenu if there are more than 10
                if tasks.count > 10 {
                    let moreMenu = NSMenu()
                    
                    for (_, task) in tasks.dropFirst(10).enumerated() {
                        var displayTitle = task.title
                        if displayTitle.count > 45 {
                            displayTitle = String(displayTitle.prefix(42)) + "..."
                        }
                        
                        let prefix = task.isCompleted ? "✓" : "○"
                        let item = NSMenuItem(
                            title: "\(prefix)  \(displayTitle)",
                            action: task.isCompleted ? nil : #selector(completeTaskFromMenu(_:)),
                            keyEquivalent: ""
                        )
                        item.target = self
                        item.representedObject = task.id
                        item.isEnabled = !task.isCompleted
                        
                        moreMenu.addItem(item)
                    }
                    
                    let moreItem = NSMenuItem(title: "   ▸ Show \(tasks.count - 10) more...", action: nil, keyEquivalent: "")
                    moreItem.submenu = moreMenu
                    menu.addItem(moreItem)
                }
            }
            
            menu.addItem(NSMenuItem.separator())
            
            // Archive section
            let archiveDescriptor = FetchDescriptor<Task>(
                predicate: #Predicate { $0.archivedAt != nil },
                sortBy: [SortDescriptor(\.archivedAt, order: .reverse)]
            )
            let archivedTasks = try context.fetch(archiveDescriptor)
            
            if !archivedTasks.isEmpty {
                let archiveMenu = NSMenu()
                
                for task in archivedTasks.prefix(10) {
                    var displayTitle = task.title
                    if displayTitle.count > 40 {
                        displayTitle = String(displayTitle.prefix(37)) + "..."
                    }
                    
                    let item = NSMenuItem(title: "✓  \(displayTitle)", action: nil, keyEquivalent: "")
                    item.isEnabled = false
                    archiveMenu.addItem(item)
                }
                
                if archivedTasks.count > 10 {
                    archiveMenu.addItem(NSMenuItem.separator())
                    let moreItem = NSMenuItem(title: "... and \(archivedTasks.count - 10) more", action: nil, keyEquivalent: "")
                    moreItem.isEnabled = false
                    archiveMenu.addItem(moreItem)
                }
                
                archiveMenu.addItem(NSMenuItem.separator())
                let clearItem = NSMenuItem(title: "Clear Archive", action: #selector(clearArchive), keyEquivalent: "")
                clearItem.target = self
                archiveMenu.addItem(clearItem)
                
                let archiveItem = NSMenuItem(title: "Archive (\(archivedTasks.count))", action: nil, keyEquivalent: "")
                archiveItem.submenu = archiveMenu
                menu.addItem(archiveItem)
                
                menu.addItem(NSMenuItem.separator())
            }
            
            // Quit
            let quitItem = NSMenuItem(title: "Quit Macchiato", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
            menu.addItem(quitItem)
            
        } catch {
            print("Failed to fetch tasks: \(error)")
        }
    }
    
    // MARK: - Text Field Action
    
    @objc func textFieldAction(_ sender: NSTextField) {
        let taskTitle = sender.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !taskTitle.isEmpty else { return }
        
        addTask(title: String(taskTitle.prefix(100)))
        sender.stringValue = ""
        
        // Close and reopen menu to show the new task
        menu.cancelTracking()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            if let button = self?.statusItem.button {
                self?.statusItem.menu?.popUp(positioning: nil, at: NSPoint(x: 0, y: button.bounds.height + 5), in: button)
            }
        }
    }
    
    @objc func completeTaskFromMenu(_ sender: NSMenuItem) {
        guard let taskId = sender.representedObject as? UUID,
              let container = AppDelegate.sharedModelContainer else { return }
        
        let context = ModelContext(container)
        let descriptor = FetchDescriptor<Task>(
            predicate: #Predicate { $0.archivedAt == nil }
        )
        
        do {
            let tasks = try context.fetch(descriptor)
            if let task = tasks.first(where: { $0.id == taskId }) {
                task.isCompleted = true
                task.completedAt = Date()
                try context.save()
                
                // Delay archival
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    task.archivedAt = Date()
                    try? context.save()
                }
            }
        } catch {
            print("Failed to complete task: \(error)")
        }
    }
    
    private func addTask(title: String) {
        guard let container = AppDelegate.sharedModelContainer else { return }
        
        let context = ModelContext(container)
        
        // Check if already at limit
        let descriptor = FetchDescriptor<Task>(
            predicate: #Predicate { $0.archivedAt == nil }
        )
        
        do {
            let activeTasks = try context.fetch(descriptor)
            if activeTasks.count >= 10 {
                // Show alert that limit reached
                let alert = NSAlert()
                alert.messageText = "Task Limit Reached"
                alert.informativeText = "You can only have 10 active tasks. Complete or archive some tasks first."
                alert.alertStyle = .warning
                alert.addButton(withTitle: "OK")
                alert.runModal()
                return
            }
            
            let newTask = Task(title: title)
            context.insert(newTask)
            try context.save()
        } catch {
            print("Failed to add task: \(error)")
        }
    }
    
    @objc func clearArchive() {
        guard let container = AppDelegate.sharedModelContainer else { return }
        
        let context = ModelContext(container)
        let descriptor = FetchDescriptor<Task>(
            predicate: #Predicate { $0.archivedAt != nil }
        )
        
        do {
            let archivedTasks = try context.fetch(descriptor)
            for task in archivedTasks {
                context.delete(task)
            }
            try context.save()
        } catch {
            print("Failed to clear archive: \(error)")
        }
    }
}
