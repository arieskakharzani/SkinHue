//
//  AppBackground.swift
//  SkinHue
//
//  Created by Arieska Kharzani on 21/06/26.
//

import SwiftUI

struct AppBackground: View {
    var body: some View {
        ZStack {
            // Warna dasar aplikasi
            Color.themeBackground.ignoresSafeArea()
            
            // Gradient di sudut kanan atas
            RadialGradient(
                gradient: Gradient(colors: [Color.themePrimary.opacity(0.3), Color.clear]),
                center: .topTrailing,
                startRadius: 5,
                endRadius: 400
            )
            .ignoresSafeArea()
        }
    }
}

#Preview {
    AppBackground()
}
