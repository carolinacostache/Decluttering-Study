//
//  PomodoroTimerView.swift
//  Decluttering Study
//
//  Created by Carolina Costache on 29/07/2026.
//

import SwiftUI
import SwiftData

struct PomodoroTimerView: View {
    @Environment(\.modelContext) private var context
    @State private var manager = PomodoroManager()
    
    // Pass in the task you want to focus on
    var task: Task
    
    var body: some View {
        VStack(spacing: 30) {
            Text(task.title)
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
            
            // The Timer Display
            Text(timeString(from: manager.timeRemaining))
                .font(.system(size: 72, weight: .bold, design: .rounded))
                .foregroundStyle(manager.state == .breakTime ? .green : .primary)
            
            Text(manager.state == .breakTime ? "Take a breather" : "Focus Time")
                .font(.headline)
                .foregroundStyle(.secondary)
            
            // Playback Controls
            HStack(spacing: 40) {
                Button(action: {
                    manager.reset()
                }) {
                    Image(systemName: "arrow.counterclockwise.circle.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(.gray)
                }
                
                Button(action: {
                    if manager.state == .running {
                        manager.pause()
                    } else {
                        manager.activeTask = task
                        manager.start()
                    }
                }) {
                    Image(systemName: manager.state == .running ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(.blue)
                }
            }
        }
        .padding()
        // Save the context when the view disappears in case a pomodoro was completed
        .onDisappear {
            try? context.save()
        }
    }
    
    // Helper to format seconds into MM:SS
    private func timeString(from seconds: Int) -> String {
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%02d:%02d", minutes, remainingSeconds)
    }
}
