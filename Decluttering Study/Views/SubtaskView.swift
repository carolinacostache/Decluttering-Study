//
//  SubtaskView.swift
//  Decluttering Study
//
//  Created by Carolina Costache on 30/07/2026.
//

import SwiftUI
import SwiftData

struct SubtaskListView: View {
    @Bindable var task: Task
    @State private var newSubtaskTitle: String = ""
    
    private var sortedSubtasks: [Subtask] {
            task.subtasks.sorted {
                if $0.isCompleted != $1.isCompleted {
                    return !$0.isCompleted && $1.isCompleted
                }

                return $0.sortOrder < $1.sortOrder
            }
        }

    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
                ForEach(sortedSubtasks) { subtask in
                    HStack {
                        Image(systemName: subtask.isCompleted ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(subtask.isCompleted ? .green : .gray)
                        
                        Text(subtask.title)
                            .strikethrough(subtask.isCompleted)
                            .foregroundColor(subtask.isCompleted ? .secondary : .primary)
                        
                        Spacer()
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        subtask.isCompleted.toggle()
                    }
                }
            }
            
            // 2. Add new subtask field
            HStack {
                Image(systemName: "plus.circle.fill")
                    .foregroundColor(.blue)
                
                TextField("Add new subtask...", text: $newSubtaskTitle)
                    .onSubmit {
                        addSubtask()
                    }
                
                if !newSubtaskTitle.trimmingCharacters(
                                    in: .whitespacesAndNewlines
                                ).isEmpty {

                                    Button("Add") {
                                        addSubtask()
                                    }
                                    .buttonStyle(.borderless)
                                }
                            }
                            .padding(.top, 4)
                        }
                    
    
    private func addSubtask() {
        let trimmedTitle = newSubtaskTitle.trimmingCharacters(in: .whitespacesAndNewlines
)
        guard !trimmedTitle.isEmpty else { return }
        
        let subtask = Subtask(
            title: trimmedTitle,
            sortOrder: task.subtasks.count,
            task: task
        )

        task.subtasks.append(subtask)

        newSubtaskTitle = ""
    }
}
