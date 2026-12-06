//
//  DashboardViewModel.swift
//  Decluttering Study
//
//  Created by Carolina Costache on 03/12/2026.
//

import Foundation
import SwiftData
import Observation

@MainActor
@Observable
final class DashboardViewModel {

    func addSampleData(to context: ModelContext) {

        let database = Course(
            name: "Database",
            colorHex: "#8B7CF6",
            semester: "Semester 1"
        )

        let artificialIntelligence = Course(
            name: "Artificial Intelligence",
            colorHex: "#FF8A65",
            semester: "Semester 1"
        )

        let task1 = Task(
            title: "Database Assignment",
            taskDescription: "Complete SQL exercises",
            dueDate: Calendar.current.date(
                byAdding: .day,
                value: 1,
                to: .now
            ),
            priority: .high,
            course: database
        )

        let task2 = Task(
            title: "AI Project",
            taskDescription: "Implement the project",
            dueDate: Calendar.current.date(
                byAdding: .day,
                value: 3,
                to: .now
            ),
            priority: .medium,
            course: artificialIntelligence
        )

        context.insert(database)
        context.insert(artificialIntelligence)

        context.insert(task1)
        context.insert(task2)

        try? context.save()
    }
}
