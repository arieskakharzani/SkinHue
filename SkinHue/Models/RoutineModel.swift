//
//  RoutineModel.swift
//  SkinHue
//
//  Created by Arieska Kharzani on 20/06/26.
//

import Foundation
import SwiftData

@Model
class RoutineStep {
    var id: UUID
    var name: String
    var brandNote: String
    var icon: String
    var targetRoutine: Int // 0 = Morning, 1 = Night, 2 = Both
    var createdAt: Date
    var isCompletedMorning: Bool = false
    var isCompletedNight: Bool = false
    
    init(name: String, brandNote: String, icon: String, targetRoutine: Int) {
        self.id = UUID()
        self.name = name
        self.brandNote = brandNote
        self.icon = icon
        self.targetRoutine = targetRoutine
        self.createdAt = Date()
        self.isCompletedMorning = false
        self.isCompletedNight = false
    }
    
    // Ambil status complete sesuai periode (0 = Morning, 1 = Night)
    func isCompleted(for period: Int) -> Bool {
        period == 0 ? isCompletedMorning : isCompletedNight
    }
    
    // Set status complete sesuai periode
    func setCompleted(_ value: Bool, for period: Int) {
        if period == 0 {
            isCompletedMorning = value
        } else {
            isCompletedNight = value
        }
    }
    
    // Step "Both" dihitung 2 slot (morning + night), step biasa 1 slot
    var totalSlots: Int {
        targetRoutine == 2 ? 2 : 1
    }
    
    var completedSlots: Int {
        switch targetRoutine {
        case 0: return isCompletedMorning ? 1 : 0
        case 1: return isCompletedNight ? 1 : 0
        default: return (isCompletedMorning ? 1 : 0) + (isCompletedNight ? 1 : 0)
        }
    }
}
