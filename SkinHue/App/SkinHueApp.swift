//
//  SkinHueApp.swift
//  SkinHue
//
//  Created by Arieska Kharzani on 17/06/26.
//

import SwiftUI
import SwiftData

@main
struct SkinHueApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
        .modelContainer(for: [RoutineStep.self, SkinLog.self])
    }
}
