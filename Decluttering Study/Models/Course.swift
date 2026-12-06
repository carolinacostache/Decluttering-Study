//
//  Course.swift
//  Decluttering Study
//
//  Created by Carolina Costache on 29/07/2026.
//

import SwiftData
import Foundation

@Model
final class Course {
    var id: UUID
    var name: String
    var colorHex: String
    var semester: String
    var createdAt: Date
    var details: String?
    
    @Relationship(
        deleteRule: .cascade,
        inverse: \Task.course)
    var tasks: [Task] = []
    
    init(
            name: String,
            colorHex: String = "#8B7CF6",
            semester: String = "",
            details: String = ""
        ) {
            self.id = UUID()
            self.name = name
            self.colorHex = colorHex
            self.semester = semester
            self.createdAt = Date()
            self.details = details
        }

}
