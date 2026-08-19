//
//  WatchChallenge17App.swift
//  Watch App
//
//  Created by gustavo on 18/08/26.
//

import SwiftUI
import SwiftData

@main
struct WatchChallenge17_Watch_AppApp: App {
    
    @State private var workoutManager = WorkoutManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(workoutManager)
        }
        .modelContainer(for: [DrinkEvent.self, DrinkArsenal.self])
    }
}
