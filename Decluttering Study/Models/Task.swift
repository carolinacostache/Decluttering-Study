//
//  Task.swift
//  Decluttering Study
//
//  Created by Carolina Costache on 29/07/2026.
//


import Foundation
import SwiftData

enum TaskPriority: String, CaseIterable, Identifiable {
    case low
    case medium
    case high

    var id: String {
        rawValue
    }
}

@Model
final class Task {

    // MARK: - Basic Information

    var id: UUID
    var title: String
    var taskDescription: String

    // MARK: - Organization

    var statusRawValue: String
    var priorityRawValue: String
    var course: Course?
    var labelsRawValue: String?

    // MARK: - Scheduling

    var dueDate: Date?
    var createdAt: Date
    var sortOrder: Int

    // MARK: - Pomodoro

    var expectedPomodoros: Int
    var pomodorosCompleted: Int

    // MARK: - Subtasks

    @Relationship(
        deleteRule: .cascade,
        inverse: \Subtask.task
    )
    var subtasks: [Subtask] = []

    // MARK: - Computed Properties
    
    var labels: [String] {
        get {
            guard let labelsRawValue,
                  let data = labelsRawValue.data(using: .utf8),
                  let decodedLabels = try? JSONDecoder().decode([String].self, from: data)
            else {
                return []
            }

            return decodedLabels
        }
        set {
            if let data = try? JSONEncoder().encode(newValue),
               let encodedLabels = String(data: data, encoding: .utf8) {
                labelsRawValue = encodedLabels
            }
        }
    }

    var status: TaskStatus {
        get {
            TaskStatus(rawValue: statusRawValue) ?? .backlog
        }
        set {
            statusRawValue = newValue.rawValue
        }
    }

    var priority: TaskPriority {
        get {
            TaskPriority(rawValue: priorityRawValue) ?? .medium
        }
        set {
            priorityRawValue = newValue.rawValue
        }
    }

    // MARK: - Initializer

    init(
        title: String,
        taskDescription: String = "",
        dueDate: Date? = nil,
        status: TaskStatus = .backlog,
        priority: TaskPriority = .medium,
        course: Course? = nil,
        expectedPomodoros: Int = 1,
        pomodorosCompleted: Int = 0
    ) {
        self.id = UUID()
        self.title = title
        self.taskDescription = taskDescription

        self.statusRawValue = status.rawValue
        self.priorityRawValue = priority.rawValue
        self.course = course
        self.labelsRawValue = nil

        self.dueDate = dueDate
        self.createdAt = Date()
        self.sortOrder = 0

        self.expectedPomodoros = max(1, expectedPomodoros)
        self.pomodorosCompleted = max(0, pomodorosCompleted)

        self.subtasks = []
    }
}
