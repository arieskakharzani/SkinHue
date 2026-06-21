//
//  SkinLogModel.swift
//  SkinHue
//
//  Created by Arieska Kharzani on 20/06/26.
//

import Foundation
import SwiftData

@Model
class SkinLog {
    var id: UUID
    var date: Date
    var conditionIndex: Int      // 0 = Irritated, 1 = Dull, dst.
    var noteText: String
    var selectedConcerns: [String] // Menyimpan daftar keluhan kulit
    var imageData: Data?         // Menyimpan foto dalam bentuk biner (Blob)
    
    init(conditionIndex: Int, noteText: String, selectedConcerns: [String], imageData: Data? = nil) {
        self.id = UUID()
        self.date = Date() // Otomatis mencatat waktu saat ini
        self.conditionIndex = conditionIndex
        self.noteText = noteText
        self.selectedConcerns = selectedConcerns
        self.imageData = imageData
    }
}
