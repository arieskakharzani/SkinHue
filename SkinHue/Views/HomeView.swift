//
//  HomeView.swift
//  SkinHue
//
//  Created by Arieska Kharzani on 19/06/26.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Query(sort: \RoutineStep.createdAt) private var allSteps: [RoutineStep]
    @Environment(\.modelContext) private var modelContext
    
    private var morningSteps: [RoutineStep] {
        allSteps.filter { $0.targetRoutine == 0 || $0.targetRoutine == 2 }
    }
    
    private var nightSteps: [RoutineStep] {
        allSteps.filter { $0.targetRoutine == 1 || $0.targetRoutine == 2 }
    }
    
    var body: some View {
        ZStack {
            AppBackground()
            
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Good Morning, Eca!☀️")
                                .font(.stixTitle)
                                .foregroundColor(.textPrimary)
                            
                            Text("Let's take care of your skin today!")
                                .font(.subheadline)
                                .foregroundColor(.textSecondary)
                        }
                        
                        Spacer()
                        
                        Button(action: { }) {
                            Image(systemName: "person.fill")
                                .foregroundColor(.themePrimary.opacity(0.8))
                                .font(.title3.weight(.semibold))
                                .padding()
                                .background(Color.white.opacity(0.4))
                                .clipShape(Circle())
                        }
                    }
                    .padding(.top, 38)
                    
                    ProgressCard(steps: allSteps)
                    
                    // Morning Card Container
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("☀️ Morning Routine")
                                .font(.body).bold()
                                .foregroundColor(.themePrimary)
                            Spacer()
                            Text("\(morningSteps.filter({$0.isCompletedMorning}).count)/\(morningSteps.count) done")
                                .font(.subheadline)
                                .foregroundColor(.textSecondary)
                        }
                        
                        if morningSteps.isEmpty {
                            Text("No morning routine added yet.")
                                .font(.subheadline)
                                .foregroundColor(.textSecondary)
                                .padding(.vertical, 4)
                        } else {
                            VStack(spacing: 12) {
                                ForEach(morningSteps) { step in
                                    RoutineRow(title: step.name, subtitle: step.brandNote, iconName: step.icon, isCompleted: Binding(
                                        get: { step.isCompletedMorning },
                                        set: { newValue in
                                            step.isCompletedMorning = newValue
                                            try? modelContext.save()
                                        }
                                    ))
                                    .id(step.isCompletedMorning)
                                }
                            }
                        }
                    }
                    .padding(16)
                    .background(Color.white.opacity(0.85))
                    .cornerRadius(24)
                    .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 6)
                    
                    // Night Card Container
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("🌙 Night Routine")
                                .font(.body).bold()
                                .foregroundColor(.themePrimary)
                            Spacer()
                            Text("\(nightSteps.filter({$0.isCompletedNight}).count)/\(nightSteps.count) done")
                                .font(.subheadline)
                                .foregroundColor(.textSecondary)
                        }
                        
                        if nightSteps.isEmpty {
                            Text("No night routine added yet.")
                                .font(.caption)
                                .foregroundColor(.textSecondary)
                                .padding(.vertical, 4)
                        } else {
                            VStack(spacing: 12) {
                                ForEach(nightSteps) { step in
                                    RoutineRow(title: step.name, subtitle: step.brandNote, iconName: step.icon, isCompleted: Binding(
                                        get: { step.isCompletedNight },
                                        set: { newValue in
                                            step.isCompletedNight = newValue
                                            try? modelContext.save()
                                        }
                                    ))
                                    .id(step.isCompletedNight)
                                }
                            }
                        }
                    }
                    .padding(16)
                    .background(Color.white.opacity(0.85))
                    .cornerRadius(24)
                    .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 6)
                    
                    Color.clear.frame(height: 80)
                }
                .padding(.horizontal, 16)
            }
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
        RoutineStep(name: "Toner", brandNote: "Hydrating Toner", icon: "💧", targetRoutine: 0),
        RoutineStep(name: "Sunscreen", brandNote: "SPF 50 PA++", icon: "🌞", targetRoutine: 0),
        RoutineStep(name: "Retinol", brandNote: "Retinol Serum", icon: "💊", targetRoutine: 1)
    ]
    
    for step in sampleSteps {
        container.mainContext.insert(step)
    }
    
    return Group {
        HomeView()
    }
    .modelContainer(container)
}
