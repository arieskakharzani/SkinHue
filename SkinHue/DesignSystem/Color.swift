//
//  ColorAndAssets.swift
//  SkinHue
//
//  Created by Arieska Kharzani on 19/06/26.
//

import SwiftUI

extension Color {
    static let themePrimary = Color(hex: "7C5CFF")       
    static let themeBackground = Color(hex: "EDE9FE")
    static let themePrimaryDark = Color(hex: "4A35A0")
    
    static let cardFill = Color(hex: "EDE9FE")
    static let routineRowFill = Color(hex: "FAFAFA")
    static let gradientTopTrailing = Color(hex: "C0B5EE")
    
    static let textPrimary = Color(hex: "1F1A3A")
    static let textSecondary = Color(hex: "6B648E")
    
    static let infoIconBackground = Color(hex: "3B82F6")
    static let infoText = Color(hex: "1E40AF")
    
    //State Colors
    static let statusSuccess = Color.green
    static let statusWarning = Color.orange
    static let statusDanger = Color(hex: "831F24")    
}

//HEX Helper
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}
