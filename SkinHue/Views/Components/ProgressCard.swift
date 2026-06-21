//
//  ProgressCard.swift
//  SkinHue
//
//  Created by Arieska Kharzani on 19/06/26.
//

import SwiftUI
import SwiftData

struct ProgressCard: View {
    let steps: [RoutineStep]
    
    // 1. Completed: total slot (morning/night) yang sudah dicentang
    private var completedCount: Int {
        steps.reduce(0) { $0 + $1.completedSlots }
    }
    
    // 2. Pending: belum centang DAN masih dalam window waktu untuk slot itu
    private var pendingCount: Int {
        let currentHour = Calendar.current.component(.hour, from: Date())
        return steps.reduce(0) { partial, step in
            var count = partial
            if (step.targetRoutine == 0 || step.targetRoutine == 2), !step.isCompletedMorning, currentHour < 10 {
                count += 1
            }
            if (step.targetRoutine == 1 || step.targetRoutine == 2), !step.isCompletedNight, currentHour < 23 {
                count += 1
            }
            return count
        }
    }
    
    // 3. Missing: belum centang DAN sudah melewati batas waktu untuk slot itu
    private var missingCount: Int {
        let currentHour = Calendar.current.component(.hour, from: Date())
        return steps.reduce(0) { partial, step in
            var count = partial
            if (step.targetRoutine == 0 || step.targetRoutine == 2), !step.isCompletedMorning, currentHour >= 10 {
                count += 1
            }
            if (step.targetRoutine == 1 || step.targetRoutine == 2), !step.isCompletedNight, currentHour >= 23 {
                count += 1
            }
            return count
        }
    }
    
    private var totalSteps: Int {
        steps.reduce(0) { $0 + $1.totalSlots }
    }
    private var progressFraction: Double {
        totalSteps > 0 ? Double(completedCount) / Double(totalSteps) : 0
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Today's Progress")
                .font(.body.bold())
                .foregroundColor(.white)

            HStack(spacing: 24) {
                ZStack {
                    Circle().stroke(Color.white.opacity(0.3), lineWidth: 8)
                    Circle()
                        .trim(from: 0.0, to: CGFloat(progressFraction))
                        .stroke(Color.white, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .rotationEffect(Angle(degrees: -90))

                    VStack(spacing: 0) {
                        Text("\(completedCount)/\(totalSteps)")
                            .font(.title3).bold()
                            .foregroundColor(.white)
                        Text("done")
                            .font(.footnote.bold())
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .frame(width: 80, height: 80)

                VStack(alignment: .leading, spacing: 6) {
                    statusRow(label: "Completed", value: "\(completedCount)")
                    statusRow(label: "Pending", value: "\(pendingCount)")
                    statusRow(label: "Missing", value: "\(missingCount)")
                }
            }
        }
        .padding(20)
        .background(LinearGradient(gradient: Gradient(colors: [Color.themePrimary, Color.themePrimaryDark]), startPoint: .topLeading, endPoint: .bottomTrailing))
        .cornerRadius(24)
        .shadow(color: Color.themePrimary.opacity(0.4), radius: 12, x: 0, y: 8)
    }
    
    private func statusRow(label: String, value: String) -> some View {
        HStack {
            Text(label).font(.body.bold()).foregroundColor(.white.opacity(0.9))
            Spacer()
            Text(value).font(.body.bold()).foregroundColor(.white)
        }
    }
}

#Preview {
    let container = try! ModelContainer(
        for: RoutineStep.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    
    let sampleSteps = [
        RoutineStep(name: "Cleanser", brandNote: "Gentle Cleanser", icon: "🧴", targetRoutine: 0),
        RoutineStep(name: "Retinol", brandNote: "Night Serum", icon: "💊", targetRoutine: 1)
    ]
    
    for step in sampleSteps {
        container.mainContext.insert(step)
    }
    
    return ProgressCard(steps: sampleSteps)
        .padding()
        .modelContainer(container)
}
