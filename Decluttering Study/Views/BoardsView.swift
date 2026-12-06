//
//  Decluttering Study
//
//  Created by Carolina Costache on 29/07/2026.
//

import SwiftUI
import SwiftData
import UniformTypeIdentifiers


enum TaskSortOption: String, CaseIterable {
    case custom = "Custom (Drag & Drop)"
    case alphabetical = "Alphabetical"
    case deadline = "Deadline Date"
    case dateMade = "Date Made"
}

enum TaskDateFilter: String, CaseIterable, Identifiable {
    case all = "Any Date"
    case overdue = "Overdue"
    case today = "Today"
    case upcoming = "Upcoming"
    case noDueDate = "No Due Date"

    var id: String { rawValue }
}

struct BoardsView: View {
    @Binding var selectedCourse: Course?

    @Query(sort: \Task.sortOrder)
    private var tasks: [Task]

    @Query(sort: \Course.name)
    private var courses: [Course]

    @State private var draggedTask: Task?
    @State private var selectedTaskForDetail: Task?
    @State private var selectedSort: TaskSortOption = .custom
    @State private var showingAddTask = false
    @State private var showingFilters = false

    // Search and filter state
    @State private var searchText = ""
    @State private var selectedStatus: TaskStatus?
    @State private var selectedPriority: TaskPriority?
    @State private var selectedDateFilter: TaskDateFilter = .all
    @State private var selectedLabels: Set<String> = []
    
    private let calendar = Calendar.current

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {

                // Active filter information
                if hasActiveFilters {
                    HStack {
                        Text("\(visibleTasks.count) matching tasks")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Spacer()

                        Button("Clear Filters") {
                            clearFilters()
                        }
                        .font(.caption)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }

                // Kanban board
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 16) {
                        ForEach(displayedStatuses, id: \.self) { status in
                            KanbanColumnView(
                                status: status,
                                tasks: sortedTasks(for: status),
                                draggedTask: $draggedTask,
                                isCustomSort: selectedSort == .custom && !hasActiveFilters,
                                allowsDragging: !hasActiveFilters,
                                selectedTaskForDetail: $selectedTaskForDetail
                            )
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle(selectedCourse?.name ?? "All Tasks")
            .background(Color(.systemGroupedBackground))
            .searchable(
                text: $searchText,
                prompt: "Search tasks and notes"
            )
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
                        Button {
                            showingFilters = true
                        } label: {
                            Image(systemName: "line.3.horizontal.decrease.circle")
                        }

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

        // Task details
        .sheet(item: $selectedTaskForDetail) { task in
            TaskDetailView(task: task)
                .presentationDetents([.large])
        }

        // Add task
        .sheet(isPresented: $showingAddTask) {
            AddTaskView(initialCourse: selectedCourse)
        }

        // Filters
        .sheet(isPresented: $showingFilters) {
            TaskFilterView(
                selectedCourse: $selectedCourse,
                selectedStatus: $selectedStatus,
                selectedPriority: $selectedPriority,
                selectedDateFilter: $selectedDateFilter,
                selectedLabels: $selectedLabels,
                courses: courses,
                availableLabels: availableLabels,
                onClear: clearFilters
            )
            .presentationDetents([.medium, .large])
        }
    }

    // MARK: - Filtered Tasks

    private var visibleTasks: [Task] {
        var result = tasks

        // Course filter
        if let selectedCourse {
            result = result.filter {
                $0.course?.id == selectedCourse.id
            }
        }

        // Status filter
        if let selectedStatus {
            result = result.filter {
                $0.status == selectedStatus
            }
        }

        // Priority filter
        if let selectedPriority {
            result = result.filter {
                $0.priority == selectedPriority
            }
        }

        // Search filter
        // Search filter
        let query = searchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        if !query.isEmpty {
            result = result.filter { task in
                task.title.localizedCaseInsensitiveContains(query) ||
                task.taskDescription.localizedCaseInsensitiveContains(query) ||
                task.labels.contains {
                    $0.localizedCaseInsensitiveContains(query)
                }
            }
        }

        // Label filter
        if !selectedLabels.isEmpty {
            result = result.filter { task in
                !selectedLabels.isDisjoint(with: task.labels)
            }
        }

        // Date filter
        let today = calendar.startOfDay(for: .now)

        switch selectedDateFilter {

        case .all:
            break

        case .overdue:
            result = result.filter { task in
                guard let dueDate = task.dueDate else {
                    return false
                }

                return dueDate < today && task.status != .done
            }

        case .today:
            result = result.filter { task in
                guard let dueDate = task.dueDate else {
                    return false
                }

                return calendar.isDateInToday(dueDate)
            }

        case .upcoming:
            result = result.filter { task in
                guard let dueDate = task.dueDate else {
                    return false
                }

                return calendar.startOfDay(for: dueDate) > today
            }

        case .noDueDate:
            result = result.filter {
                $0.dueDate == nil
            }
        }

        return result
    }
    
    private var availableLabels: [String] {
        var labels: [String] = []

        for task in tasks {
            for label in task.labels {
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

    // MARK: - Active Filters

    private var hasActiveFilters: Bool {
        selectedCourse != nil ||
        selectedStatus != nil ||
        selectedPriority != nil ||
        selectedDateFilter != .all ||
        !selectedLabels.isEmpty ||
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var displayedStatuses: [TaskStatus] {
        if let selectedStatus {
            return [selectedStatus]
        }

        return TaskStatus.allCases
    }

    private func clearFilters() {
        selectedCourse = nil
        selectedStatus = nil
        selectedPriority = nil
        selectedDateFilter = .all
        selectedLabels.removeAll()
        searchText = ""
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
                $0.title.localizedCaseInsensitiveCompare($1.title)
                    == .orderedAscending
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

// MARK: - Task Filter View

struct TaskFilterView: View {
    @Environment(\.dismiss) private var dismiss

    @Binding var selectedCourse: Course?
    @Binding var selectedStatus: TaskStatus?
    @Binding var selectedPriority: TaskPriority?
    @Binding var selectedDateFilter: TaskDateFilter
    @Binding var selectedLabels: Set<String>

    let courses: [Course]
    let availableLabels: [String]
    let onClear: () -> Void

    var body: some View {
        NavigationStack {
            Form {

                // Course
                Section("Course") {
                    Picker("Course", selection: $selectedCourse) {
                        Text("All Courses")
                            .tag(Course?.none)

                        ForEach(courses) { course in
                            Text(course.name)
                                .tag(Course?.some(course))
                        }
                    }
                }

                // Status
                Section("Task Status") {
                    Picker("Status", selection: $selectedStatus) {
                        Text("All Statuses")
                            .tag(TaskStatus?.none)

                        ForEach(TaskStatus.allCases, id: \.self) { status in
                            Text(status.rawValue)
                                .tag(TaskStatus?.some(status))
                        }
                    }
                }

                // Priority
                Section("Priority") {
                    Picker("Priority", selection: $selectedPriority) {
                        Text("All Priorities")
                            .tag(TaskPriority?.none)

                        ForEach(TaskPriority.allCases, id: \.self) { priority in
                            Text(priority.rawValue.capitalized)
                                .tag(TaskPriority?.some(priority))
                        }
                    }
                }

                // Due date
                Section("Due Date") {
                    Picker("Date", selection: $selectedDateFilter) {
                        ForEach(TaskDateFilter.allCases) { filter in
                            Text(filter.rawValue)
                                .tag(filter)
                        }
                    }
                }
                
                // Labels
                Section("Labels") {

                    if availableLabels.isEmpty {
                        Text("No labels created yet.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(availableLabels, id: \.self) { label in

                            Toggle(
                                label,
                                isOn: Binding(
                                    get: {
                                        selectedLabels.contains(label)
                                    },
                                    set: { isSelected in
                                        if isSelected {
                                            selectedLabels.insert(label)
                                        } else {
                                            selectedLabels.remove(label)
                                        }
                                    }
                                )
                            )
                        }
                    }
                }
            }
            .navigationTitle("Filter Tasks")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Clear All") {
                        onClear()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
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
        let allowsDragging: Bool
        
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

                            } else if allowsDragging {
                                TaskCardView(task: task)
                                    .onDrag {
                                        self.draggedTask = task
                                        return NSItemProvider(object: task.id.uuidString as NSString)
                                    }
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        selectedTaskForDetail = task
                                    }

                            } else {
                                TaskCardView(task: task)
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

