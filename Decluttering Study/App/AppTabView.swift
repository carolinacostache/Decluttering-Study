//
//  AppTabView.swift
//  Decluttering Study
//
//  Created by Carolina Costache on 03/12/2026.
//


import SwiftUI
import SwiftData

struct AppTabView: View {

    @State private var selectedTab = 0
    @State private var selectedCourse: Course?

    var body: some View {
        TabView(selection: $selectedTab) {

            DashboardView(
                onCourseSelected: { course in
                    selectedCourse = course
                    selectedTab = 1
                }
            )
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }
            .tag(0)

            BoardsView(selectedCourse: $selectedCourse)
                .tabItem {
                    Label("Boards", systemImage: "rectangle.split.3x1")
                }
                .tag(1)

            CalendarView()
                .tabItem {
                    Label("Calendar", systemImage: "calendar")
                }
                .tag(2)

            FocusView()
                .tabItem {
                    Label("Focus", systemImage: "timer")
                }
                .tag(3)

            StatisticsView()
                .tabItem {
                    Label("Stats", systemImage: "chart.bar.fill")
                }
                .tag(4)
        }
        .tint(.purple)
    }
}
