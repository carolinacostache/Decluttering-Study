//
//  CalendarView.swift
//  Decluttering Study
//
//  Created by Carolina Costache on 03/12/2026.
//



import SwiftUI
import SwiftData

enum CalendarDisplayMode: String, CaseIterable {
    case month = "Month"
    case week = "Week"
    case agenda = "Agenda"
}

struct CalendarView: View {
    @Query(sort: \Task.dueDate) private var tasks: [Task]

    @State private var selectedMode: CalendarDisplayMode = .month
    @State private var selectedDate: Date = .now
    @State private var showingAddTask = false
    @State private var selectedTask: Task?

    private let calendar = Calendar.current

    private var tasksWithDueDates: [Task] {
        tasks
            .filter { $0.dueDate != nil }
            .sorted {
                ($0.dueDate ?? .distantFuture) <
                ($1.dueDate ?? .distantFuture)
            }
    }

    private var selectedDayTasks: [Task] {
        tasksWithDueDates.filter {
            calendar.isDate($0.dueDate!, inSameDayAs: selectedDate)
        }
    }

    private var overdueTasks: [Task] {
        tasksWithDueDates.filter {
            guard let dueDate = $0.dueDate else { return false }

            return dueDate < calendar.startOfDay(for: .now) &&
                   $0.status != .done
        }
    }

    private var upcomingTasks: [Task] {
        tasksWithDueDates.filter {
            guard let dueDate = $0.dueDate else { return false }

            return dueDate >= calendar.startOfDay(for: .now) ||
                   $0.status == .done
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {

                // View selector
                Picker("Calendar View", selection: $selectedMode) {
                    ForEach(CalendarDisplayMode.allCases, id: \.self) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                // Calendar navigation
                calendarHeader

                // Selected calendar layout
                Group {
                    switch selectedMode {
                    case .month:
                        monthView

                    case .week:
                        weekView

                    case .agenda:
                        agendaView
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(.top)
            .navigationTitle("Calendar")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        selectedDate = .now
                    } label: {
                        Text("Today")
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddTask = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddTask) {
                AddTaskView(initialDueDate: selectedDate)
            }
            .sheet(item: $selectedTask) { task in
                TaskDetailView(task: task)
            }
        }
    }

    // MARK: - Calendar Header

    private var calendarHeader: some View {
        HStack {
            Button {
                moveCalendar(by: -1)
            } label: {
                Image(systemName: "chevron.left")
                    .fontWeight(.semibold)
            }

            Spacer()

            Text(headerTitle)
                .font(.title3)
                .fontWeight(.bold)

            Spacer()

            Button {
                moveCalendar(by: 1)
            } label: {
                Image(systemName: "chevron.right")
                    .fontWeight(.semibold)
            }
        }
        .padding(.horizontal)
    }

    private var headerTitle: String {
        switch selectedMode {
        case .month:
            return selectedDate.formatted(
                .dateTime.month(.wide).year()
            )

        case .week:
            guard let interval = calendar.dateInterval(
                of: .weekOfYear,
                for: selectedDate
            ) else {
                return selectedDate.formatted(date: .abbreviated, time: .omitted)
            }

            let endDate = calendar.date(
                byAdding: .day,
                value: -1,
                to: interval.end
            ) ?? interval.end

            let start = interval.start.formatted(
                .dateTime.day().month(.abbreviated)
            )

            let end = endDate.formatted(
                .dateTime.day().month(.abbreviated).year()
            )

            return "\(start) – \(end)"

        case .agenda:
            return "All Scheduled Tasks"
        }
    }

    private func moveCalendar(by amount: Int) {
        let component: Calendar.Component =
            selectedMode == .month ? .month : .weekOfYear

        guard let newDate = calendar.date(
            byAdding: component,
            value: amount,
            to: selectedDate
        ) else { return }

        selectedDate = newDate
    }

    // MARK: - Month View

    private var monthView: some View {
        VStack(spacing: 12) {

            weekdayHeader

            let columns = Array(
                repeating: GridItem(.flexible(), spacing: 2),
                count: 7
            )

            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(monthDates, id: \.self) { date in
                    CalendarDayCell(
                        date: date,
                        selectedDate: selectedDate,
                        currentMonth: selectedDate,
                        tasks: tasksForDate(date),
                        onSelect: {
                            selectedDate = date
                        }
                    )
                }
            }
            .padding(.horizontal, 8)

            Divider()
                .padding(.horizontal)

            selectedDateTasks
        }
    }

    private var weekdayHeader: some View {
        let symbols = orderedWeekdaySymbols

        return HStack(spacing: 2) {
            ForEach(symbols, id: \.self) { symbol in
                Text(symbol)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 8)
    }

    private var orderedWeekdaySymbols: [String] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let firstWeekday = calendar.firstWeekday - 1

        return Array(symbols[firstWeekday...]) +
               Array(symbols[..<firstWeekday])
    }

    private var monthDates: [Date] {
        guard let firstDay = calendar.date(
            from: calendar.dateComponents(
                [.year, .month],
                from: selectedDate
            )
        ) else {
            return []
        }

        let weekday = calendar.component(.weekday, from: firstDay)
        let offset = (weekday - calendar.firstWeekday + 7) % 7

        guard let gridStart = calendar.date(
            byAdding: .day,
            value: -offset,
            to: firstDay
        ) else {
            return []
        }

        return (0..<42).compactMap {
            calendar.date(byAdding: .day, value: $0, to: gridStart)
        }
    }

    // MARK: - Week View

    private var weekView: some View {
        VStack(spacing: 16) {
            weekdayHeader

            HStack(spacing: 4) {
                ForEach(weekDates, id: \.self) { date in
                    Button {
                        selectedDate = date
                    } label: {
                        VStack(spacing: 8) {
                            Text(date.formatted(.dateTime.weekday(.narrow)))
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Text(date.formatted(.dateTime.day()))
                                .font(.headline)
                                .foregroundStyle(
                                    calendar.isDate(date, inSameDayAs: selectedDate)
                                    ? .white : .primary
                                )
                                .frame(width: 38, height: 38)
                                .background {
                                    if calendar.isDate(
                                        date,
                                        inSameDayAs: selectedDate
                                    ) {
                                        Circle().fill(Color.purple)
                                    } else if calendar.isDateInToday(date) {
                                        Circle().stroke(Color.purple, lineWidth: 1.5)
                                    }
                                }

                            HStack(spacing: 3) {
                                ForEach(
                                    Array(tasksForDate(date).prefix(3).enumerated()),
                                    id: \.offset
                                ) { _, task in
                                    Circle()
                                        .fill(courseColor(task.course))
                                        .frame(width: 5, height: 5)
                                }
                            }
                            .frame(height: 6)
                        }
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 6)

            Divider()
                .padding(.horizontal)

            selectedDateTasks
        }
    }

    private var weekDates: [Date] {
        guard let interval = calendar.dateInterval(
            of: .weekOfYear,
            for: selectedDate
        ) else {
            return []
        }

        return (0..<7).compactMap {
            calendar.date(byAdding: .day, value: $0, to: interval.start)
        }
    }

    // MARK: - Agenda View

    private var agendaView: some View {
        List {
            if !overdueTasks.isEmpty {
                Section {
                    ForEach(overdueTasks) { task in
                        TaskCalendarRow(task: task) {
                            selectedTask = task
                        }
                    }
                } header: {
                    Label("Overdue", systemImage: "exclamationmark.circle")
                        .foregroundStyle(.red)
                }
            }

            if !upcomingTasks.isEmpty {
                Section("Upcoming") {
                    ForEach(upcomingTasks) { task in
                        TaskCalendarRow(task: task) {
                            selectedTask = task
                        }
                    }
                }
            }

            if overdueTasks.isEmpty && upcomingTasks.isEmpty {
                ContentUnavailableView(
                    "No Scheduled Tasks",
                    systemImage: "calendar",
                    description: Text("Tasks with due dates will appear here.")
                )
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Selected Date Tasks

    private var selectedDateTasks: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(selectedDate.formatted(
                    .dateTime.weekday(.wide).day().month(.wide)
                ))
                .font(.headline)

                Spacer()

                Text("\(selectedDayTasks.count) tasks")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal)

            if selectedDayTasks.isEmpty {
                ContentUnavailableView(
                    "Nothing Scheduled",
                    systemImage: "calendar.badge.checkmark",
                    description: Text("You have no tasks due on this date.")
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(selectedDayTasks) { task in
                        TaskCalendarRow(task: task) {
                            selectedTask = task
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
    }

    // MARK: - Helpers

    private func tasksForDate(_ date: Date) -> [Task] {
        tasksWithDueDates.filter {
            calendar.isDate($0.dueDate!, inSameDayAs: date)
        }
    }

    private func courseColor(_ course: Course?) -> Color {
        guard let hex = course?.colorHex else {
            return .gray
        }

        let cleanedHex = hex.trimmingCharacters(
            in: CharacterSet.alphanumerics.inverted
        )

        guard let value = UInt64(cleanedHex, radix: 16) else {
            return .gray
        }

        return Color(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }
}

// MARK: - Calendar Day Cell

private struct CalendarDayCell: View {
    let date: Date
    let selectedDate: Date
    let currentMonth: Date
    let tasks: [Task]
    let onSelect: () -> Void

    private let calendar = Calendar.current

    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: 5) {
                Text(date.formatted(.dateTime.day()))
                    .font(.system(size: 15, weight: isSelected ? .bold : .regular))
                    .foregroundStyle(dayTextColor)

                HStack(spacing: 3) {
                    ForEach(Array(tasks.prefix(3).enumerated()), id: \.offset) { _, task in
                        Circle()
                            .fill(courseColor(task.course))
                            .frame(width: 5, height: 5)
                    }
                }
                .frame(height: 6)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.purple)
                } else if calendar.isDateInToday(date) {
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.purple, lineWidth: 1.5)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!calendar.isDate(date, equalTo: currentMonth, toGranularity: .month))
    }

    private var isSelected: Bool {
        calendar.isDate(date, inSameDayAs: selectedDate)
    }

    private var dayTextColor: Color {
        if isSelected {
            return .white
        }

        if !calendar.isDate(date, equalTo: currentMonth, toGranularity: .month) {
            return .secondary.opacity(0.4)
        }

        return .primary
    }

    private func courseColor(_ course: Course?) -> Color {
        guard let hex = course?.colorHex else {
            return .gray
        }

        let cleanedHex = hex.trimmingCharacters(
            in: CharacterSet.alphanumerics.inverted
        )

        guard let value = UInt64(cleanedHex, radix: 16) else {
            return .gray
        }

        return Color(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }
}

// MARK: - Task Calendar Row

private struct TaskCalendarRow: View {
    let task: Task
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(courseColor)
                    .frame(width: 5)

                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.body)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)

                    HStack(spacing: 6) {
                        if let course = task.course {
                            Text(course.name)
                                .foregroundStyle(courseColor)
                        }

                        Text("•")
                            .foregroundStyle(.secondary)

                        Text(task.status.rawValue)
                            .foregroundStyle(.secondary)
                    }
                    .font(.caption)
                }

                Spacer()

                if let dueDate = task.dueDate {
                    Text(dueDate.formatted(date: .omitted, time: .omitted))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var courseColor: Color {
        guard let hex = task.course?.colorHex else {
            return .gray
        }

        let cleanedHex = hex.trimmingCharacters(
            in: CharacterSet.alphanumerics.inverted
        )

        guard let value = UInt64(cleanedHex, radix: 16) else {
            return .gray
        }

        return Color(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }
}
