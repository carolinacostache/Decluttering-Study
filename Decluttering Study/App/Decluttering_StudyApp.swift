//
//  Decluttering_StudyApp.swift
//  Decluttering Study
//
//  Created by Carolina Costache on 29/07/2026.
//

//import SwiftUI
//import SwiftData
//
//@main
//struct StudyBoardApp: App {
//
//    var body: some Scene {
//        WindowGroup {
//            AppTabView()
//        }
//        .modelContainer(
//            for: [Course.self, Task.self, Subtask.self],
//            inMemory: false
//        )
//    }
//}

import SwiftUI
import SwiftData

@main
struct StudyBoardApp: App {

    let container: ModelContainer

    init() {
        do {
            let schema = Schema([
                Course.self,
                Task.self,
                Subtask.self
            ])

            let configuration = ModelConfiguration(
                "DeclutteringStudyStore",
                schema: schema,
                isStoredInMemoryOnly: false
            )

            container = try ModelContainer(
                for: schema,
                configurations: [configuration]
            )

            print("MODEL CONTAINER CREATED")
            print("Persistent store:", configuration.url)

        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            AppTabView()
        }
        .modelContainer(container)
    }
}
