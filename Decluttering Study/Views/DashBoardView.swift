//
//  DashBoardView.swift
//  Decluttering Study
//
//  Created by Carolina Costache on 29/07/2026.
//

import SwiftUI
import SwiftData
import Charts

struct DashboardView: View {
    var onCourseSelected: (Course) -> Void = { _ in }
    @Environment(\.modelContext) private var modelContext
    
    @Query(sort: \Task.dueDate) private var allTasks: [Task]
    @Query(sort: \Course.name) private var courses: [Course]
    @State private var showingAddCourse = false
    @State private var activeTaskForTimer: Task?
    @State private var selectedTaskForDetail: Task?
    @State private var selectedCourseForEditing: Course?
    @State private var coursePendingDeletion: Course?
    @State private var showingDeleteConfirmation = false
    
    // Computed property to filter out completed tasks and tasks without deadlines
    private var overdueTasks: [Task] {
        allTasks.filter {
            $0.status != .done &&
            $0.dueDate != nil &&
            $0.dueDate! < Calendar.current.startOfDay(for: Date())
        }
    }

    private var upcomingDeadlines: [Task] {
        allTasks.filter {
            guard let dueDate = $0.dueDate else {
                return false
            }

            return $0.status != .done &&
                   dueDate >= Calendar.current.startOfDay(for: Date())
        }
    }
    
    var body: some View {
        NavigationStack {
            List {
                
                Section(header: Text("Workload Overview")) {
                                    Chart {
                                        ForEach(TaskStatus.allCases, id: \.self) { status in
                                            // Calculate how many tasks are in this specific status
                                            let taskCount = allTasks.filter { $0.status == status }.count
                                            
                                            BarMark(
                                                x: .value("Status", status.rawValue),
                                                y: .value("Tasks", taskCount)
                                            )
                                            // We can reuse your existing color logic here
                                            .foregroundStyle(color(for: status))
                                            // Adds a nice rounded corner to the bars
                                            .cornerRadius(4)
                                        }
                                    }
                                    .frame(height: 200)
                                    .padding(.vertical, 8)
                                    // Hide the Y-axis grid lines for a cleaner look
                                    .chartYAxis {
                                        AxisMarks(position: .leading)
                                    }
                                }
                
                
                Section {
                    if courses.isEmpty {
                        Text("No courses yet. Add your first course!")
                            .foregroundStyle(.secondary)
                            .padding(.vertical, 8)
                    } else {
                        LazyVGrid(
                            columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ],
                            spacing: 12
                        ) {
                            ForEach(courses) { course in
                                let courseColor = Color(hex: course.colorHex)
                                let totalTasks = course.tasks.count
                                let completedTasks = course.tasks.filter {
                                    $0.status == .done
                                }.count

                                    VStack(alignment: .leading, spacing: 12) {

                                        HStack {
                                            Image(systemName: "book.closed.fill")
                                                .font(.title3)
                                                .foregroundStyle(courseColor)

                                            Spacer()

                                            Text("\(completedTasks)/\(totalTasks)")
                                                .font(.caption)
                                                .fontWeight(.semibold)
                                                .foregroundStyle(.secondary)

                                            Menu {
                                                Button {
                                                    selectedCourseForEditing = course
                                                } label: {
                                                    Label("Edit Course", systemImage: "pencil")
                                                }

                                                Divider()

                                                Button(role: .destructive) {
                                                    coursePendingDeletion = course
                                                    showingDeleteConfirmation = true
                                                } label: {
                                                    Label("Delete Course", systemImage: "trash")
                                                }

                                            } label: {
                                                Image(systemName: "ellipsis")
                                                    .font(.headline)
                                                    .foregroundStyle(.secondary)
                                                    .padding(6)
                                                    .contentShape(Rectangle())
                                            }
                                        }

                                        Text(course.name)
                                            .font(.headline)
                                            .lineLimit(2)
                                            .frame(maxWidth: .infinity, alignment: .leading)

                                        VStack(alignment: .leading, spacing: 5) {
                                            ProgressView(
                                                value: totalTasks > 0
                                                    ? Double(completedTasks) / Double(totalTasks)
                                                    : 0
                                            )
                                            .tint(courseColor)

                                            Text(
                                                totalTasks == 0
                                                    ? "No tasks yet"
                                                    : "\(completedTasks) of \(totalTasks) completed"
                                            )
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                        }
                                    }
                                    .padding(14)
                                    .frame(maxWidth: .infinity, minHeight: 125)
                                    .background(courseColor.opacity(0.12))
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                                    .contentShape(RoundedRectangle(cornerRadius: 16))
                                    .onTapGesture {
                                        onCourseSelected(course)
                                    }
                            }
                        }
                        .padding(.vertical, 6)
                    }
                } header: {
                    Text("My Courses")
                }
                
                Section(header: Text("Overdue")) {
                    if overdueTasks.isEmpty {
                        Text("You're all caught up!")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(overdueTasks) { task in
                            DashboardTaskRow(
                                task: task,
                                selectedTaskForDetail: $selectedTaskForDetail
                            )
                        }
                    }
                }

                
                Section(header: Text("Upcoming Deadlines")) {
                    if upcomingDeadlines.isEmpty {
                        Text("No upcoming deadlines. Great job!")
                            .foregroundColor(.secondary)
                            .padding(.vertical, 8)
                    } else {
                        ForEach(upcomingDeadlines) { task in
                            DashboardTaskRow(
                                task: task,
                                selectedTaskForDetail: $selectedTaskForDetail
                            )
                        }
                    }
                }
            }
            .navigationTitle("Dashboard")
                        .background(Color(.systemGroupedBackground))
                        .toolbar {
                            // Add this toolbar item
                            ToolbarItem(placement: .primaryAction) {
                                Button {
                                    showingAddCourse = true
                                } label: {
                                    Image(systemName: "folder.badge.plus")
                                }
                            }
                        }
                        // Add this sheet modifier
                        .sheet(isPresented: $showingAddCourse) {
                            AddCourseView()
                        }
                        .sheet(item: $activeTaskForTimer) { task in
                                        PomodoroTimerView(task: task)
                                            .presentationDetents([.medium, .large])
                                    }
                        .sheet(item: $selectedTaskForDetail) { task in
                            TaskDetailView(task: task)
                        }
                        .sheet(item: $selectedCourseForEditing) { course in
                            EditCourseView(course: course)
                        }
                        .confirmationDialog(
                            "Delete Course?",
                            isPresented: $showingDeleteConfirmation,
                            titleVisibility: .visible,
                            presenting: coursePendingDeletion
                        ) { course in

                            Button("Delete Course and All Tasks", role: .destructive) {
                                deleteCourse(course)
                            }

                            Button("Cancel", role: .cancel) {
                                coursePendingDeletion = nil
                            }

                        } message: { course in

                            Text("""
                            Are you sure you want to delete "\(course.name)"?

                            This will permanently delete the course and all \(course.tasks.count) tasks assigned to it, including their subtasks. This action cannot be undone.
                            """)

                        }
        }
            }
    
    private func deleteCourse(_ course: Course) {
        modelContext.delete(course)

        do {
            try modelContext.save()
            coursePendingDeletion = nil
        } catch {
            print("Failed to delete course: \(error.localizedDescription)")
        }
    }
            
            // 2. Added the missing color helper function for the Chart
            private func color(for status: TaskStatus) -> Color {
                switch status {
                case .backlog: return .gray
                case .todo: return .blue
                case .inProgress: return .orange
                case .done: return .green
                case .review: return .purple
                    }
                }
            }
struct DashboardTaskRow: View {

    let task: Task
    @Binding var selectedTaskForDetail: Task?

    var body: some View {

        HStack {

            VStack(alignment: .leading, spacing: 6) {

                Text(task.title)
                    .font(.headline)

                Text(task.status.rawValue.uppercased())
                    .font(.system(size: 10, weight: .bold))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(statusColor.opacity(0.2))
                    .foregroundStyle(statusColor)
                    .cornerRadius(4)
            }

            Spacer()

            if let dueDate = task.dueDate {

                VStack(alignment: .trailing, spacing: 4) {

                    Text(dueDate, format: .dateTime.month().day())
                        .font(.subheadline)
                        .bold()

                    if let hoursUntilDue = Calendar.current.dateComponents(
                        [.hour],
                        from: Date(),
                        to: dueDate
                    ).hour, hoursUntilDue < 48 {

                        Text("Due Soon!")
                            .font(.caption2)
                            .foregroundStyle(.red)
                            .bold()
                    }
                }
            }
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
        .onTapGesture {
            selectedTaskForDetail = task
        }
    }

    private var statusColor: Color {
        switch task.status {
        case .backlog: return .gray
        case .todo: return .blue
        case .inProgress: return .orange
        case .done: return .green
        case .review: return .purple
        }
    }
}



extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(
            in: CharacterSet.alphanumerics.inverted
        )

        let value = UInt64(hex, radix: 16) ?? 0

        self.init(
            .sRGB,
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255,
            opacity: 1
        )
    }
}

