//
//  TaskDetailView.swift
//  Decluttering Study
//
//  Created by Carolina Costache on 30/07/2026.
//



import SwiftUI
import SwiftData

struct TaskDetailView: View {

    @Bindable var task: Task

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Course.name) private var courses: [Course]

    @State private var showingFocusTimer = false
    @State private var hasDueDate = false
    @State private var showingDeleteConfirmation = false

    var body: some View {

        NavigationStack {

            Form {

                // MARK: - Task Information

                Section(header: Text("Task Info")) {

                    TextField("Title", text: $task.title)
                        .font(.headline)

                    TextField(
                        "Notes...",
                        text: $task.taskDescription,
                        axis: .vertical
                    )
                    .lineLimit(3...6)
                }

                // MARK: - Subtasks

                Section(header: Text("Subtasks")) {

                    SubtaskListView(task: task)
                }

                // MARK: - Details

                Section(header: Text("Details")) {

                    Picker("Course", selection: $task.course) {

                        Text("None")
                            .tag(Course?(nil))

                        ForEach(courses) { course in
                            Text(course.name)
                                .tag(Course?(course))
                        }
                    }

                    Picker("Status", selection: $task.status) {

                        Text("Backlog").tag(TaskStatus.backlog)
                        Text("To Do").tag(TaskStatus.todo)
                        Text("In Progress").tag(TaskStatus.inProgress)
                        Text("Review").tag(TaskStatus.review)
                        Text("Done").tag(TaskStatus.done)
                    }

                    Picker("Priority", selection: $task.priority) {

                        Text("Low").tag(TaskPriority.low)
                        Text("Medium").tag(TaskPriority.medium)
                        Text("High").tag(TaskPriority.high)
                    }

                    Toggle("Set due date", isOn: $hasDueDate)

                    if hasDueDate {

                        DatePicker(
                            "Due Date",
                            selection: Binding(
                                get: { task.dueDate ?? .now },
                                set: { task.dueDate = $0 }
                            ),
                            displayedComponents: .date
                        )
                    }
                }

                // MARK: - Focus

                Section(header: Text("Focus")) {

                    Button {
                        showingFocusTimer = true
                    } label: {
                        Label(
                            "Start Focus Session",
                            systemImage: "timer"
                        )
                        .fontWeight(.semibold)
                    }
                }

                // MARK: - Delete Task

                Section {

                    Button(role: .destructive) {
                        showingDeleteConfirmation = true
                    } label: {
                        Label("Delete Task", systemImage: "trash")
                    }
                }
            }

            .navigationTitle("Edit Task")
            .navigationBarTitleDisplayMode(.inline)

            .toolbar {

                ToolbarItem(placement: .confirmationAction) {

                    Button("Done") {
                        dismiss()
                    }
                }
            }

            .onAppear {
                hasDueDate = task.dueDate != nil
            }

            .onChange(of: hasDueDate) { _, isEnabled in

                if !isEnabled {
                    task.dueDate = nil
                } else if task.dueDate == nil {
                    task.dueDate = .now
                }
            }

            .confirmationDialog(
                "Delete Task?",
                isPresented: $showingDeleteConfirmation,
                titleVisibility: .visible
            ) {

                Button("Delete Task", role: .destructive) {
                    deleteTask()
                }

                Button("Cancel", role: .cancel) { }

            } message: {

                Text("""
                Are you sure you want to delete "\(task.title)"?

                This will permanently delete the task and all its subtasks. This action cannot be undone.
                """)
            }

            .sheet(isPresented: $showingFocusTimer) {

                PomodoroTimerView(task: task)
                    .presentationDetents([.medium, .large])
            }
        }
    }

    // MARK: - Delete Task

    private func deleteTask() {

        modelContext.delete(task)

        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Failed to delete task: \(error.localizedDescription)")
        }
    }
}
