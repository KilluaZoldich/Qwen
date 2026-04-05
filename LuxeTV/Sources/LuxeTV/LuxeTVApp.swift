//
//  LuxeTVApp.swift
//  LuxeTV
//
//  App entry point with High Fashion UI philosophy
//

import SwiftUI

@main
struct LuxeTVApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(minWidth: 1200, minHeight: 800)
        }
        .windowStyle(.hiddenTitleBar) // Nasconde la title bar per look immersivo
        .defaultSize(width: 1400, height: 900)
    }
}
