//
//  Challenge17App.swift
//  Challenge17
//
//  Created by gustavo on 18/08/26.
//

import SwiftUI
import SwiftData

@main
struct Challenge17App: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(for: [DrinkEvent.self, DrinkArsenal.self])
        }
    }
}
