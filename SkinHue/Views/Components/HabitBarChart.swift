//
//  HabitBarChart.swift
//  SkinHue
//
//  Created by Arieska Kharzani on 19/06/26.
//

import SwiftUI
import SwiftData

struct HabitBarChart: View {
    @Query private var allSteps: [RoutineStep]
    let days = ["M", "T", "W", "T", "F", "S", "S"]
    
    private var currentDayIndex: Int {
        let weekday = Calendar.current.component(.weekday, from: Date())
        return weekday == 1 ? 6 : weekday - 2
    }
    
    private var currentProgressFraction: CGFloat {
        let totalSlots = allSteps.reduce(0) { $0 + $1.totalSlots }
        guard totalSlots > 0 else { return 0.0 }
        let completed = allSteps.reduce(0) { $0 + $1.completedSlots }
        return CGFloat(completed) / CGFloat(totalSlots)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Routine Consistency")
                        .font(.headline)
                        .foregroundColor(.textPrimary)
                    Text("This week")
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)
                }
                Spacer()
                Text("\(Int(currentProgressFraction * 100))%")
                    .font(.largeTitle).bold().foregroundColor(.themePrimary)
            }
            
            HStack(alignment: .bottom, spacing: 12) {
                ForEach(0..<7, id: \.self) { index in
                    VStack(spacing: 8) {
                        Spacer()
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.themePrimary.opacity(index == currentDayIndex ? 1.0 : 0.4))
                            .frame(height: max(index == currentDayIndex ? currentProgressFraction * 100 : 20, 6))
                        Text(days[index])
                            .font(.caption).bold().foregroundColor(.textSecondary)
                    }
                }
            }
            .frame(height: 130)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(24)
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.white.opacity(0.5), lineWidth: 1.5))
        .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 8)
    }
}

#Preview {
    let container = try! ModelContainer(
        for: RoutineStep.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    
    let sampleSteps = [
        RoutineStep(name: "Cleanser", brandNote: "Gentle", icon: "🧴", targetRoutine: 2)
    ]
    container.mainContext.insert(sampleSteps[0])
    
    return HabitBarChart()
        .padding()
        .modelContainer(container)
}
