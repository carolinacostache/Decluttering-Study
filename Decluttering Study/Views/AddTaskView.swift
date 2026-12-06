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
    @Query private var allTasks: [Task]
    
    // Task State
    @State private var title: String = ""
    @State private var taskDescription: String = ""
    @State private var priority: TaskPriority = .medium
    @State private var status: TaskStatus = .backlog
    @State private var selectedCourse: Course?
    @State private var selectedLabels: [String] = []
    @State private var newLabelName = ""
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
                    
                    Section(header: Text("Labels")) {

                        // Currently selected labels
                        if !selectedLabels.isEmpty {
                            LazyVGrid(
                                columns: [GridItem(.adaptive(minimum: 100))],
                                alignment: .leading
                            ) {
                                ForEach(selectedLabels, id: \.self) { label in
                                    Button {
                                        removeLabel(label)
                                    } label: {
                                        HStack(spacing: 5) {
                                            Text(label)
                                            Image(systemName: "xmark.circle.fill")
                                        }
                                        .font(.caption)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 7)
                                        .background(Color.purple.opacity(0.15))
                                        .foregroundStyle(.purple)
                                        .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        // Create a new label
                        HStack {
                            TextField("New label...", text: $newLabelName)

                            Button("Add") {
                                addLabel(newLabelName)
                            }
                            .disabled(newLabelName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }

                        // Existing labels available for reuse
                        let availableLabels = allTasks
                            .flatMap { $0.labels }
                            .reduce(into: [String]()) { result, label in
                                if !result.contains(where: {
                                    $0.localizedCaseInsensitiveCompare(label) == .orderedSame
                                }) {
                                    result.append(label)
                                }
                            }
                            .sorted()

                        if !availableLabels.filter({ label in
                            !selectedLabels.contains(where: {
                                $0.localizedCaseInsensitiveCompare(label) == .orderedSame
                            })
                        }).isEmpty {

                            Text("Previously used")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            LazyVGrid(
                                columns: [GridItem(.adaptive(minimum: 100))],
                                alignment: .leading
                            ) {
                                ForEach(availableLabels.filter { label in
                                    !selectedLabels.contains(where: {
                                        $0.localizedCaseInsensitiveCompare(label) == .orderedSame
                                    })
                                }, id: \.self) { label in

                                    Button {
                                        addLabel(label)
                                    } label: {
                                        Text("+ \(label)")
                                            .font(.caption)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 7)
                                            .background(Color.gray.opacity(0.12))
                                            .foregroundStyle(.primary)
                                            .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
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
    
    private func addLabel(_ name: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedName.isEmpty else { return }

        // Prevent duplicate labels
        guard !selectedLabels.contains(where: {
            $0.localizedCaseInsensitiveCompare(trimmedName) == .orderedSame
        }) else {
            newLabelName = ""
            return
        }

        // Reuse the existing spelling if this label already exists
        let existingLabel = allTasks
            .flatMap { $0.labels }
            .first {
                $0.localizedCaseInsensitiveCompare(trimmedName) == .orderedSame
            }

        selectedLabels.append(existingLabel ?? trimmedName)
        newLabelName = ""
    }

    private func removeLabel(_ label: String) {
        selectedLabels.removeAll { $0 == label }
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
        newTask.labels = selectedLabels
        
        context.insert(newTask)
        
        do {
            try context.save()
            dismiss()
        } catch {
            print("Failed to save task: \(error.localizedDescription)")
        }
    }
}
