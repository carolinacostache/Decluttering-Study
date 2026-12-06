//
//  Subtask.swift
//  Decluttering Study
//
//  Created by Carolina Costache on 29/07/2026.
//
import SwiftData
import Foundation

@Model
final class Subtask {
    var id: UUID
    var title: String
    var isCompleted: Bool
    var sortOrder: Int
    
    var task: Task?
    
    init(
            title: String,
            sortOrder: Int = 0,
            task: Task? = nil
        ) {
            self.id = UUID()
            self.title = title
            self.isCompleted = false
            self.sortOrder = sortOrder
            self.task = task
        }
}
