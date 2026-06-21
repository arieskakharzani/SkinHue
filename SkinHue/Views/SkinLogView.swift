//
//  SkinLogView.swift
//  SkinHue
//
//  Created by Arieska Kharzani on 19/06/26.
//

import SwiftUI
import SwiftData
import PhotosUI // Diperlukan untuk mengakses galeri foto secara native

struct SkinLogView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @State private var selectedCondition = 2
    @State private var noteText = ""
    @State private var selectedConcerns: Set<String> = ["Oiliness"]
    
    // State untuk PhotosPicker (Fitur unggah foto progress asli)
    @State private var showImagePicker = false
    @State private var imageSource: UIImagePickerController.SourceType = .photoLibrary
    @State private var showSourceDialog = false
    @State private var pickerItem: PhotosPickerItem? = nil
    @State private var selectedImageData: Data? = nil
    
    let conditions = [
        (emoji: "😓", label: "Irritated"),
        (emoji: "😐", label: "Dull"),
        (emoji: "🙂", label: "Normal"),
        (emoji: "😊", label: "Good"),
        (emoji: "🤩", label: "Glowing")
    ]
    
    let concerns = ["Acne", "Oiliness", "Redness", "Sensitivity", "Dryness", "Dark Spots"]
    
    var body: some View {
        ZStack {
            AppBackground()
            
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 16) {
                    
                    // Header
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "chevron.left")
                                .font(.body.bold())
                                .foregroundColor(.textPrimary)
                        }
                        Spacer()
                        Text("Skin Log")
                            .font(.body).bold()
                            .foregroundColor(.textPrimary)
                        Spacer()
                        Color.clear.frame(width: 20, height: 20)
                    }
                    .padding(.top, 16)
                    
                    // Condition Card
                    VStack(alignment: .leading, spacing: 14) {
                        Text("How is your skin today?")
                            .font(.subheadline).bold()
                            .foregroundColor(.textPrimary)
                        
                        HStack(spacing: 4) {
                            ForEach(0..<conditions.count, id: \.self) { index in
                                Button(action: { selectedCondition = index }) {
                                    VStack(spacing: 6) {
                                        Text(conditions[index].emoji)
                                            .font(.title2)
                                        Text(conditions[index].label)
                                            .font(.footnote)
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.8)
                                            .foregroundColor(selectedCondition == index ? .themePrimary : .textSecondary.opacity(0.6))
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .background(selectedCondition == index ? Color.themeBackground.opacity(0.4) : Color.clear)
                                    .cornerRadius(12)
                                }
                            }
                        }
                    }
                    .padding(16)
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(LinearGradient(
                                colors: [.white.opacity(0.5), .clear],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ), lineWidth: 1.5)
                    )
                    .cornerRadius(24)
                    .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 8)
                    
                    // Notes Card
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Notes (optional)")
                            .font(.subheadline).bold()
                            .foregroundColor(.textSecondary)
                        
                        TextField("Write how your skin feels...", text: $noteText, axis: .vertical)
                            .lineLimit(3)
                            .font(.footnote)
                    }
                    .padding(16)
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(LinearGradient(
                                colors: [.white.opacity(0.5), .clear],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ), lineWidth: 1.5)
                    )
                    .cornerRadius(24)
                    .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 8)
                    
                    // Concerns Card
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Skin Concerns")
                            .font(.subheadline).bold()
                            .foregroundColor(.textPrimary)
                        
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            ForEach(concerns, id: \.self) { concern in
                                concernChip(title: concern)
                            }
                        }
                    }
                    .padding(16)
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(LinearGradient(
                                colors: [.white.opacity(0.5), .clear],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ), lineWidth: 1.5)
                    )
                    .cornerRadius(24)
                    .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 8)
                    
                    // Photo Card (Dinamis: Galeri & Kamera)
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Photo Progress")
                                .font(.subheadline).bold()
                                .foregroundColor(.textPrimary)
                            Text("(optional)")
                                .font(.footnote)
                                .foregroundColor(.textSecondary)
                        }
                        
                        Button(action: { showSourceDialog = true }) {
                            if let selectedImageData, let uiImage = UIImage(data: selectedImageData) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 75, height: 75)
                                    .cornerRadius(12)
                                    .clipped()
                            } else {
                                VStack(spacing: 6) {
                                    Image(systemName: "plus")
                                        .font(.body)
                                    Text("Add Photo")
                                        .font(.system(size: 11))
                                }
                                .foregroundColor(.textSecondary)
                                .frame(width: 75, height: 75)
                                .background(Color.themeBackground.opacity(0.2))
                                .cornerRadius(12)
                            }
                        }
                        // Dialog pilihan sumber foto
                        .confirmationDialog("Select Photo Source", isPresented: $showSourceDialog, titleVisibility: .visible) {
                            Button("Take Photo") {
                                imageSource = .camera
                                showImagePicker = true
                            }
                            Button("Choose from Gallery") {
                                imageSource = .photoLibrary
                                showImagePicker = true
                            }
                            Button("Cancel", role: .cancel) {}
                        }
                        // Menampilkan sheet Kamera atau Galeri yang dipilih
                        .sheet(isPresented: $showImagePicker) {
                            ImagePicker(selectedData: $selectedImageData, sourceType: imageSource)
                                .ignoresSafeArea()
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(LinearGradient(
                                colors: [.white.opacity(0.5), .clear],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ), lineWidth: 1.5)
                    )
                    .cornerRadius(24)
                    .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 8)
        
                    //save button
                    Button(action: saveSkinLog) {
                        Text("Save Log")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.themePrimary)
                            .cornerRadius(16)
                    }
                    .padding(.top, 10)
                    
                    Color.clear.frame(height: 40)
                }
                .padding(.horizontal, 16)
            }
        }
    }
    
    private func concernChip(title: String) -> some View {
        let isSelected = selectedConcerns.contains(title)
        return Button(action: {
            if isSelected { selectedConcerns.remove(title) }
            else { selectedConcerns.insert(title) }
        }) {
            Text(title)
                .font(.caption)
                .foregroundColor(isSelected ? .white : .textSecondary.opacity(0.8))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(isSelected ? Color.themePrimary : Color.black.opacity(0.02))
                .cornerRadius(16)
        }
    }
    
    // --- TAMBAHAN FUNGSI STRUKTUR PENYIMPANAN SWIFTDATA ---
    private func saveSkinLog() {
        let newLog = SkinLog(
            conditionIndex: selectedCondition,
            noteText: noteText,
            selectedConcerns: Array(selectedConcerns),
            imageData: selectedImageData
        )
        
        modelContext.insert(newLog)
        
        // Memaksa SwiftData melakukan penyimpanan instan ke disk database
        do {
            try modelContext.save()
            print("🎉 Jurnal Skin Log berhasil disimpan secara permanen!")
        } catch {
            print("❌ Gagal menyimpan Skin Log: \(error.localizedDescription)")
        }
        
        dismiss()
    }
}

#Preview {
    let container = try! ModelContainer(
        for: SkinLog.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    
    return Group {
        SkinLogView()
    }
    .modelContainer(container)
}
