//
//  MainTabView.swift
//  SkinHue
//
//  Created by Arieska Kharzani on 17/06/26.
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            RoutineView()
                .tabItem {
                    Label("Routine", systemImage: "checklist")
                }
                .tag(1)
            
            CalendarView()
                .tabItem {
                    Label("Calendar", systemImage: "calendar")
                }
                .tag(2)
            
            InsightsView()
                .tabItem {
                    Label("Insights", systemImage: "sparkles")
                }
                .tag(3)
        }

        .accentColor(.themePrimary)
    }
}

#Preview {
    MainTabView()
}
