//
//  PomodoroManager.swift
//  Decluttering Study
//
//  Created by Carolina Costache on 29/07/2026.
//


import Foundation
import SwiftUI
import SwiftData

enum PomodoroState: Equatable {
    case idle
    case running
    case paused
    case breakTime
}

@Observable
final class PomodoroManager {

    var state: PomodoroState = .idle
    var timeRemaining: Int = 25 * 60

    var activeTask: Task?

    private var timer: Timer?

    let workDuration = 25 * 60
    let breakDuration = 5 * 60

    func start() {
        guard state == .idle || state == .paused else { return }
        guard timer == nil else { return }

        state = .running

        timer = Timer.scheduledTimer(
            withTimeInterval: 1,
            repeats: true
        ) { [weak self] _ in
            self?.tick()
        }
    }

    func pause() {
        guard state == .running else { return }

        state = .paused
        timer?.invalidate()
        timer = nil
    }

    func startBreak() {
        guard state == .breakTime else { return }

        state = .breakTime

        timer?.invalidate()
        timer = Timer.scheduledTimer(
            withTimeInterval: 1,
            repeats: true
        ) { [weak self] _ in
            self?.tick()
        }
    }

    func reset() {
        timer?.invalidate()
        timer = nil

        state = .idle
        timeRemaining = workDuration
    }

    private func tick() {
        if timeRemaining > 0 {
            timeRemaining -= 1
        } else {
            completeSession()
        }
    }

    private func completeSession() {
        timer?.invalidate()
        timer = nil

        if state == .running {
            activeTask?.pomodorosCompleted += 1

            state = .breakTime
            timeRemaining = breakDuration

        } else if state == .breakTime {
            state = .idle
            timeRemaining = workDuration
        }
    }

    deinit {
        timer?.invalidate()
    }
}
