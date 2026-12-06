//
//  EditCourseView.swift
//  Decluttering Study
//
//  Created by Carolina Costache on 06/12/2026.
//


import SwiftUI
import SwiftData
import UIKit

struct EditCourseView: View {
    @Environment(\.dismiss) private var dismiss

    let course: Course

    @State private var courseName: String
    @State private var semester: String
    @State private var courseDetails: String
    @State private var selectedColor: Color

    init(course: Course) {
        self.course = course

        _courseName = State(initialValue: course.name)
        _semester = State(initialValue: course.semester)
        _courseDetails = State(initialValue: course.details ?? "")
        _selectedColor = State(initialValue: Color(hex: course.colorHex))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Course Information") {
                    TextField("Course Name", text: $courseName)

                    TextField("Semester", text: $semester)

                    TextField(
                        "Course Details",
                        text: $courseDetails,
                        axis: .vertical
                    )
                    .lineLimit(3...6)
                }

                Section("Appearance") {
                    ColorPicker(
                        "Course Label Color",
                        selection: $selectedColor
                    )

                    HStack {
                        Text("Preview")
                        Spacer()

                        Text(courseName.isEmpty ? "Course Name" : courseName)
                            .fontWeight(.semibold)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(selectedColor.opacity(0.2))
                            .foregroundStyle(selectedColor)
                            .clipShape(Capsule())
                    }
                }
            }
            .navigationTitle("Edit Course")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveChanges()
                    }
                    .disabled(
                        courseName.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty
                    )
                }
            }
        }
    }

    private func saveChanges() {
        course.name = courseName.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        course.semester = semester.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        course.details = courseDetails.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        course.colorHex = selectedColor.toHex() ?? course.colorHex

        dismiss()
    }
}
