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
    @Query private var allTasks: [Task]

    @State private var showingFocusTimer = false
    @State private var hasDueDate = false
    @State private var showingDeleteConfirmation = false
    @State private var newLabelName = ""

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
                
                // MARK: - Labels

                Section(header: Text("Labels")) {

                    // Labels currently assigned to this task
                    if !task.labels.isEmpty {
                        LazyVGrid(
                            columns: [GridItem(.adaptive(minimum: 100))],
                            alignment: .leading
                        ) {
                            ForEach(task.labels, id: \.self) { label in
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
                        .disabled(
                            newLabelName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        )
                    }

                    // Reusable labels from other tasks
                    if !availableLabels.isEmpty {
                        Text("Previously used")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        LazyVGrid(
                            columns: [GridItem(.adaptive(minimum: 100))],
                            alignment: .leading
                        ) {
                            ForEach(availableLabels, id: \.self) { label in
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
    
    
    private var availableLabels: [String] {
        var labels: [String] = []

        for otherTask in allTasks where otherTask.id != task.id {
            for label in otherTask.labels {
                let alreadyExists = labels.contains {
                    $0.localizedCaseInsensitiveCompare(label) == .orderedSame
                }

                if !alreadyExists {
                    labels.append(label)
                }
            }
        }

        return labels.sorted()
    }
    
    private func addLabel(_ name: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedName.isEmpty else { return }

        guard !task.labels.contains(where: {
            $0.localizedCaseInsensitiveCompare(trimmedName) == .orderedSame
        }) else {
            newLabelName = ""
            return
        }

        let existingLabel = availableLabels.first {
            $0.localizedCaseInsensitiveCompare(trimmedName) == .orderedSame
        }

        var updatedLabels = task.labels
        updatedLabels.append(existingLabel ?? trimmedName)

        task.labels = updatedLabels
        newLabelName = ""
    }

    private func removeLabel(_ label: String) {
        task.labels = task.labels.filter { $0 != label }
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
