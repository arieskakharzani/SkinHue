//
//  AddStepSheet.swift
//  SkinHue
//
//  Created by Arieska Kharzani on 19/06/26.
//

import SwiftUI
import SwiftData

struct AddStepSheet: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var modelContext
    
    var editingStep: RoutineStep? // Opsional untuk mendeteksi mode edit
    
    @State private var skincareName = ""
    @State private var brandNote = ""
    @State private var selectedTime = 0
    @State private var selectedIcon = "🧴"
    
    let icons = ["🧴", "💧", "✨", "🌞", "💊", "🧼", "🌿", "🧪"]
    
    init(editingStep: RoutineStep? = nil) {
        self.editingStep = editingStep
        // Setup State awal jika dalam mode edit
        if let step = editingStep {
            _skincareName = State(initialValue: step.name)
            _brandNote = State(initialValue: step.brandNote)
            _selectedTime = State(initialValue: step.targetRoutine)
            _selectedIcon = State(initialValue: step.icon)
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark")
                        .font(.body.bold())
                        .foregroundColor(.textPrimary)
                        .padding(10)
                        .background(Color.black.opacity(0.05))
                        .clipShape(Circle())
                }
                Spacer()
                Text(editingStep == nil ? "Add Step" : "Edit Step")
                    .font(.body).bold()
                    .foregroundColor(.textPrimary)
                Spacer()
                Button(action: saveRoutine) {
                    Image(systemName: "checkmark")
                        .font(.body.bold())
                        .foregroundColor(.white)
                        .padding(10)
                        .background(Color.themePrimary)
                        .clipShape(Circle())
                }
            }
            .padding(.top, 10)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Skincare Name")
                    .font(.body).bold()
                    .foregroundColor(.textPrimary)
                TextField("e.g. Sunscreen", text: $skincareName)
                    .font(.body)
                    .padding()
                    .background(Color.black.opacity(0.05))
                    .cornerRadius(12)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Brand/Note")
                    .font(.body).bold()
                    .foregroundColor(.textPrimary)
                TextField("e.g. Gentle Cleanser", text: $brandNote)
                    .font(.body)
                    .padding()
                    .background(Color.black.opacity(0.05))
                    .cornerRadius(12)
            }
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Icon")
                    .font(.body).bold()
                    .foregroundColor(.textPrimary)
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 12) {
                    ForEach(icons, id: \.self) { emoji in
                        Text(emoji)
                            .font(.title2)
                            .padding(.vertical, 12)
                            .frame(maxWidth: .infinity)
                            .background(selectedIcon == emoji ? Color.themePrimary.opacity(0.2) : Color.themeBackground.opacity(0.3))
                            .cornerRadius(12)
                            .onTapGesture {
                                selectedIcon = emoji
                            }
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Routine")
                    .font(.body).bold()
                    .foregroundColor(.textPrimary)
                HStack(spacing: 10) {
                    timeSelectionButton(title: "☀️ Morning", index: 0)
                    timeSelectionButton(title: "🌙 Night", index: 1)
                    timeSelectionButton(title: "☀️🌙 Both", index: 2)
                }
            }
            Spacer()
        }
        .padding(24)
        .background(Color.white)
    }
    
    private func timeSelectionButton(title: String, index: Int) -> some View {
        Button(action: { selectedTime = index }) {
            Text(title)
                .font(.body.weight(.medium)) // Fix Dynamic Type dari custom .subheadline sebelumnya
                .foregroundColor(selectedTime == index ? .white : .textPrimary)
                .padding(.vertical, 10)
                .padding(.horizontal, 14)
                .background(selectedTime == index ? Color.themePrimary : Color.black.opacity(0.03))
                .cornerRadius(20)
        }
    }
    
    private func saveRoutine() {
        // Validasi agar tidak menyimpan data kosong
        guard !skincareName.isEmpty else { return }
        
        if let step = editingStep {
            // Mode Edit: Update data yang sudah ada
            step.name = skincareName
            step.brandNote = brandNote
            step.icon = selectedIcon
            step.targetRoutine = selectedTime
        } else {
            // Mode Tambah Baru: Buat objek baru dan masukkan ke context
            let newStep = RoutineStep(name: skincareName, brandNote: brandNote, icon: selectedIcon, targetRoutine: selectedTime)
            modelContext.insert(newStep)
        }
        
        //paksa SwiftData untuk menyimpan ke disk saat ini juga
        do {
            try modelContext.save()
            print("🎉 Data rutinitas berhasil disimpan secara permanen!")
        } catch {
            print("❌ Gagal menyimpan data: \(error.localizedDescription)")
        }
        
        dismiss()
    }
}

#Preview {
    // Membuat container sementara (in-memory) untuk preview
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: RoutineStep.self, configurations: config)
    
    return AddStepSheet()
        .modelContainer(container)
}
