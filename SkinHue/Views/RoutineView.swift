//
//  RoutineView.swift
//  SkinHue
//
//  Created by Arieska Kharzani on 19/06/26.
//

import SwiftUI
import SwiftData

// Mode sheet: bedain Add vs Edit secara eksplisit lewat enum + Identifiable
// supaya .sheet(item:) selalu dapet data yang benar, gak ada celah timing.
enum RoutineSheetMode: Identifiable {
    case add
    case edit(RoutineStep)
    
    var id: String {
        switch self {
        case .add: return "add"
        case .edit(let step): return step.id.uuidString
        }
    }
}

struct RoutineView: View {
    @Query(sort: \RoutineStep.createdAt) private var allSteps: [RoutineStep]
    @Environment(\.modelContext) private var modelContext
    
    @State private var selectedRoutineTab = 0
    @State private var sheetMode: RoutineSheetMode? = nil
    
    private var filteredSteps: [RoutineStep] {
        allSteps.filter { step in
            selectedRoutineTab == 0 ? (step.targetRoutine == 0 || step.targetRoutine == 2) : (step.targetRoutine == 1 || step.targetRoutine == 2)
        }
    }
    
    var body: some View {
        ZStack {
            AppBackground()
            
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    Text("My Routine")
                        .font(.title).bold()
                        .foregroundColor(.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 16)
                    
                    // Segmented Control
                    HStack(spacing: 4) {
                        Button(action: { withAnimation { selectedRoutineTab = 0 } }) {
                            Text("☀️ Morning")
                                .font(.subheadline).bold()
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(selectedRoutineTab == 0 ? Color.white : Color.clear)
                                .cornerRadius(40)
                        }
                        .foregroundColor(.textPrimary)
                        
                        Button(action: { withAnimation { selectedRoutineTab = 1 } }) {
                            Text("🌙 Night")
                                .font(.subheadline).bold()
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(selectedRoutineTab == 1 ? Color.white : Color.clear)
                                .cornerRadius(40)
                        }
                        .foregroundColor(.textPrimary)
                    }
                    .padding(4)
                    .background(Color.black.opacity(0.06))
                    .cornerRadius(40)
                    
                    // Content Container Card
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text(selectedRoutineTab == 0 ? "☀️ Morning Routine" : "🌙 Night Routine")
                                .font(.body).bold()
                                .foregroundColor(.themePrimary)
                            Spacer()
                            Text("\(filteredSteps.filter({$0.isCompleted(for: selectedRoutineTab)}).count)/\(filteredSteps.count) completed")
                                .font(.subheadline)
                                .foregroundColor(.textSecondary)
                        }
                        
                        if filteredSteps.isEmpty {
                            Text("No routines here yet.")
                                .font(.subheadline)
                                .foregroundColor(.textSecondary)
                                .padding(.vertical, 8)
                        } else {
                            VStack(spacing: 12) {
                                ForEach(filteredSteps) { step in
                                    RoutineRow(
                                        title: step.name,
                                        subtitle: step.brandNote,
                                        iconName: step.icon,
                                        isCompleted: Binding(
                                            get: { step.isCompleted(for: selectedRoutineTab) },
                                            set: { newValue in
                                                step.setCompleted(newValue, for: selectedRoutineTab)
                                                try? modelContext.save()
                                            }
                                        )
                                    )
                                    .id(step.isCompleted(for: selectedRoutineTab))
                                    .contextMenu {
                                        Button {
                                            sheetMode = .edit(step)
                                        } label: { Label("Edit Item", systemImage: "pencil") }
                                        Button(role: .destructive) {
                                            modelContext.delete(step)
                                            try? modelContext.save()
                                        } label: { Label("Delete Item", systemImage: "trash") }
                                    }
                                }
                            }
                        }
                        
                        Button(action: {
                            sheetMode = .add
                        }) {
                            Text("Add Routine")
                                .font(.subheadline).bold()
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.themePrimary)
                                .cornerRadius(16)
                        }
                        .padding(.top, 4)
                    }
                    .padding(16)
                    .background(Color.white)
                    .cornerRadius(24)
                    .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.white.opacity(0.5), lineWidth: 1.5))
                    .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 8)
                    
                    TipsBanner(text: "Consistent routine gives the best results!")
                    
                    HabitBarChart()
                    
                    Color.clear.frame(height: 80)
                }
                .padding(.horizontal, 16)
            }
        }
        .sheet(item: $sheetMode) { mode in
            switch mode {
            case .add:
                AddStepSheet()
            case .edit(let step):
                AddStepSheet(editingStep: step)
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
        RoutineStep(name: "Retinol", brandNote: "Retinol Serum", icon: "💊", targetRoutine: 1)
    ]
    
    for step in sampleSteps {
        container.mainContext.insert(step)
    }
    
    return Group {
        RoutineView()
    }
    .modelContainer(container)
}
