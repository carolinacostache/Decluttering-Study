//
//  AddCourseView.swift
//  Decluttering Study
//
//  Created by Carolina Costache on 29/07/2026.
//

import SwiftUI
import SwiftData
import UIKit

struct AddCourseView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    
    @State private var courseName: String = ""
    @State private var selectedColor: Color = .blue
    @State private var courseDetails: String = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Course Details")) {
                    TextField("Course Name (e.g., Data Structures)", text: $courseName)
                    
                    ColorPicker("Course Label Color", selection: $selectedColor)
                    
                    TextField("Course details", text: $courseDetails, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("New Course")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveCourse()
                    }
                    .disabled(courseName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
    
    private func saveCourse() {
        // Convert SwiftUI Color to a hex string for CloudKit/SwiftData compatibility
        let hexString = selectedColor.toHex() ?? "#0000FF"
        
        let newCourse = Course(name: courseName.trimmingCharacters(in: .whitespacesAndNewlines), colorHex: hexString, details: courseDetails.trimmingCharacters(in: .whitespacesAndNewlines))
        context.insert(newCourse)
        
        do {
            try context.save()
            dismiss()
        } catch {
            print("Failed to save course: \(error.localizedDescription)")
        }
    }
}

// MARK: - Color Extension for Hex Conversion
extension Color {

    func toHex() -> String? {
        let uiColor = UIColor(self)

        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0

        guard uiColor.getRed(
            &red,
            green: &green,
            blue: &blue,
            alpha: &alpha
        ) else {
            return nil
        }

        return String(
            format: "#%02X%02X%02X",
            Int(red * 255),
            Int(green * 255),
            Int(blue * 255)
        )
    }
}
