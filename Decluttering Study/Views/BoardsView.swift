//
//  ContentView.swift
//  Decluttering Study
//
//  Created by Carolina Costache on 29/07/2026.
//

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

// 1. Define our sorting options
enum TaskSortOption: String, CaseIterable {
    case custom = "Custom (Drag & Drop)"
    case alphabetical = "Alphabetical"
    case deadline = "Deadline Date"
    case dateMade = "Date Made"
}

struct BoardsView: View {
    @Binding var selectedCourse: Course?

    @Query(sort: \Task.sortOrder) private var tasks: [Task]

    @State private var draggedTask: Task?
    @State private var selectedTaskForDetail: Task?
    @State private var selectedSort: TaskSortOption = .custom
    @State private var showingAddTask = false

    var body: some View {
        NavigationStack {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 16) {
                    ForEach(TaskStatus.allCases, id: \.self) { status in
                        KanbanColumnView(
                            status: status,
                            tasks: sortedTasks(for: status),
                            draggedTask: $draggedTask,
                            isCustomSort: selectedSort == .custom,
                            selectedTaskForDetail: $selectedTaskForDetail
                        )
                    }
                }
                .padding()
            }
            .navigationTitle(selectedCourse?.name ?? "All Tasks")
            .background(Color(.systemGroupedBackground))
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Picker("Sort By", selection: $selectedSort) {
                        ForEach(TaskSortOption.allCases, id: \.self) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack {
                        if selectedCourse != nil {
                            Button("All Tasks") {
                                selectedCourse = nil
                            }
                        }

                        Button {
                            showingAddTask = true
                        } label: {
                            Image(systemName: "plus")
                        }
                    }
                }
            }
        }
        .sheet(item: $selectedTaskForDetail) { task in
            TaskDetailView(task: task)
                .presentationDetents([.large])
        }
        .sheet(isPresented: $showingAddTask) {
            AddTaskView(initialCourse: selectedCourse)
        }
    }

    private var visibleTasks: [Task] {
        guard let selectedCourse else {
            return tasks
        }

        return tasks.filter {
            $0.course?.id == selectedCourse.id
        }
    }

    // MARK: - Sorting Logic

    private func sortedTasks(for status: TaskStatus) -> [Task] {
        let filtered = visibleTasks.filter {
            $0.status == status
        }

        switch selectedSort {
        case .custom:
            return filtered

        case .alphabetical:
            return filtered.sorted {
                $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending
            }

        case .deadline:
            return filtered.sorted {
                if let d1 = $0.dueDate, let d2 = $1.dueDate {
                    return d1 < d2
                }
                if $0.dueDate != nil {
                    return true
                }
                if $1.dueDate != nil {
                    return false
                }
                return $0.title < $1.title
            }

        case .dateMade:
            return filtered.sorted {
                $0.createdAt > $1.createdAt
            }
        }
    }
}

    // MARK: - Column View
    struct KanbanColumnView: View {
        let status: TaskStatus
        let tasks: [Task]
        @Binding var draggedTask: Task?
        let isCustomSort: Bool // New property to check sort status
        
        @Binding var selectedTaskForDetail: Task?
        
        var body: some View {
            VStack(alignment: .leading, spacing: 12) {
                Text(status.rawValue.uppercased())
                    .font(.subheadline)
                    .bold()
                    .foregroundColor(.secondary)
                    .padding(.horizontal)
                
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 10) {
                        ForEach(tasks) { task in
                            if isCustomSort {
                                // Manual Reordering Allowed
                                TaskCardView(task: task)
                                    .onDrag {
                                        self.draggedTask = task
                                        return NSItemProvider(object: task.id.uuidString as NSString)
                                    }
                                    .onDrop(of: [UTType.plainText], delegate: TaskDropDelegate(
                                        destinationTask: task,
                                        draggedTask: $draggedTask,
                                        status: status,
                                        columnTasks: tasks
                                    ))
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        selectedTaskForDetail = task
                                    }
                            } else {
                                // Strict Sorting Applied: Allow drag out, but disable reordering on drop
                                TaskCardView(task: task)
                                    .onDrag {
                                        self.draggedTask = task
                                        return NSItemProvider(object: task.id.uuidString as NSString)
                                    }
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        selectedTaskForDetail = task
                                    }
                            }
                        }
                    }
                    .padding(.horizontal)
                    .frame(maxWidth: .infinity, minHeight: 200, alignment: .top)
                }
            }
            .frame(width: 300)
            .padding(.vertical)
            .background(Color(.secondarySystemGroupedBackground))
            .cornerRadius(12)
            // General column drop target (always active so we can move cards between columns)
            .onDrop(of: [UTType.plainText], isTargeted: nil) { providers in
                if let draggedTask = draggedTask, draggedTask.status != status {
                    draggedTask.status = status
                    
                    // If custom sorting is active, put it at the bottom of the new column
                    if isCustomSort {
                        draggedTask.sortOrder = tasks.count
                    }
                    
                    self.draggedTask = nil
                    return true
                }
                return false
            }
        }
    }
    
    // MARK: - Drop Delegate for Reordering (Unchanged)
    struct TaskDropDelegate: DropDelegate {
        let destinationTask: Task
        @Binding var draggedTask: Task?
        let status: TaskStatus
        let columnTasks: [Task]
        
        func dropEntered(info: DropInfo) {
            guard let dragged = draggedTask, dragged != destinationTask else { return }
            
            if dragged.status != status {
                dragged.status = status
            }
            
            guard let fromIndex = columnTasks.firstIndex(of: dragged),
                  let toIndex = columnTasks.firstIndex(of: destinationTask) else { return }
            
            if fromIndex != toIndex {
                var reorderedTasks = columnTasks
                let offset = toIndex > fromIndex ? toIndex + 1 : toIndex
                reorderedTasks.move(fromOffsets: IndexSet(integer: fromIndex), toOffset: offset)
                
                for (index, task) in reorderedTasks.enumerated() {
                    task.sortOrder = index
                }
            }
        }
        
        func performDrop(info: DropInfo) -> Bool {
            self.draggedTask = nil
            return true
        }
    }
    
    // MARK: - Card View (Unchanged)
    struct TaskCardView: View {
        let task: Task
        
        var body: some View {
            VStack(alignment: .leading, spacing: 8) {
                Text(task.title)
                    .font(.headline)
                
                HStack {
                    Text(task.course?.name ?? "No Course")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.2))
                        .cornerRadius(8)
                    
                    Spacer()
                    
                    if let dueDate = task.dueDate {
                        Text(dueDate, format: .dateTime.month().day())
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    
                    Image(systemName: "flag.fill")
                        .foregroundColor(task.priority == .high ? .red : .gray)
                        .font(.caption)
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(10)
            .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
        }
    }

