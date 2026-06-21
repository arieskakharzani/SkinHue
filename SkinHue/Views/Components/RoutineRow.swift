//
//  RoutineRow.swift
//  SkinHue
//
//  Created by Arieska Kharzani on 19/06/26.
//

import SwiftUI

struct RoutineRow: View {
    let title: String
    let subtitle: String
    let iconName: String
    @Binding var isCompleted: Bool
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.themeBackground.opacity(0.8))
                    .frame(width: 44, height: 44)
                Text(iconName)
                    .font(.title)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.textPrimary)
                Text(subtitle)
                    .font(.footnote)
                    .foregroundColor(.textSecondary)
            }
            
            Spacer()
            
            Button(action: {
                withAnimation(.spring()) {
                    isCompleted.toggle()
                }
            }) {
                Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                    .resizable()
                    .frame(width: 24, height: 24)
                    .foregroundColor(isCompleted ? .themePrimary : Color.gray.opacity(0.3))
                    .padding(10)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding()
        .background(Color.white.opacity(0.8))
        .cornerRadius(16)
        // Menambahkan shadow lembut di setiap baris item
        .shadow(color: Color.black.opacity(0.2), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    RoutineRow(title: "Cleanser", subtitle: "Gentle Cleanser", iconName: "🧴", isCompleted: .constant(true))
        .padding()
        .background(Color.themeBackground)
}
