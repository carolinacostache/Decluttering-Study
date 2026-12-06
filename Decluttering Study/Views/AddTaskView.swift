//
//  AddTaskView.swift
//  Decluttering Study
//
//  Created by Carolina Costache on 29/07/2026.
//

import SwiftUI
import SwiftData

struct AddTaskView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    
    // Fetch available courses to populate the Picker
    @Query(sort: \Course.name) private var courses: [Course]
    
    // Task State
    @State private var title: String = ""
    @State private var taskDescription: String = ""
    @State private var priority: TaskPriority = .medium
    @State private var status: TaskStatus = .backlog
    @State private var selectedCourse: Course?
    init(
        initialCourse: Course? = nil,
        initialDueDate: Date? = nil
    ) {
        _selectedCourse = State(initialValue: initialCourse)
        _dueDate = State(initialValue: initialDueDate ?? .now)
    }
    @State private var hasDueDate = true
    @State private var dueDate = Date()
    @State private var expectedPomodoros: Int = 1
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Task Details")) {
                    TextField("What needs to be done?", text: $title)
                    TextField("Additional notes...", text: $taskDescription, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                Section(header: Text("Organization")) {
                    Picker("Course", selection: $selectedCourse) {
                        Text("None").tag(Course?(nil))
                        ForEach(courses) { course in
                            Text(course.name).tag(Course?(course))
                        }
                    }
                    
                    Picker("Status", selection: $status) {
                        Text("Backlog").tag(TaskStatus.backlog)
                        Text("To Do").tag(TaskStatus.todo)
                        Text("In Progress").tag(TaskStatus.inProgress)
                        Text("Review").tag(TaskStatus.review)
                        Text("Done").tag(TaskStatus.done)
                    }
                    
                    Picker("Priority", selection: $priority) {
                        Text("Low").tag(TaskPriority.low)
                        Text("Medium").tag(TaskPriority.medium)
                        Text("High").tag(TaskPriority.high)
                    }
                }
                
                Section(header: Text("Scheduling & Focus")) {
                    Toggle("Set due date", isOn: $hasDueDate)
                    
                    if hasDueDate {
                        DatePicker(
                            "Due Date",
                            selection: $dueDate,
                            displayedComponents: .date
                        )
                    }
                    
                    Stepper("Pomodoros: \(expectedPomodoros)", value: $expectedPomodoros, in: 1...10)
                }
            }
            .navigationTitle("New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveTask() }
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
    
    private func saveTask() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDescription = taskDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        
        let newTask = Task(
            title: trimmedTitle,
            taskDescription: trimmedDescription,
            dueDate: hasDueDate ? dueDate : nil,
            status : status,
            priority: priority,
            course: selectedCourse
        )
        
        newTask.expectedPomodoros = expectedPomodoros
        
        context.insert(newTask)
        
        do {
            try context.save()
            dismiss()
        } catch {
            print("Failed to save task: \(error.localizedDescription)")
        }
    }
}
