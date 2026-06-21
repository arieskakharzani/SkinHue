//
//  TipsBanner.swift
//  SkinHue
//
//  Created by Arieska Kharzani on 19/06/26.
//

import SwiftUI

struct TipsBanner: View {
    let text: String
    
    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            ZStack {
                // Menggunakan warna semantik terpusat
                Circle()
                    .fill(Color.infoIconBackground)
                    .frame(width: 42, height: 42)
                
                Text("💡")
                    .font(.title3)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Tips for you")
                    .font(.subheadline)
                    .bold()
                    .foregroundColor(.infoText) // Menggunakan warna semantik terpusat
                
                Text(text)
                    .font(.caption2)
                    .foregroundColor(.infoText.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity)
        // Background dinamis berdasarkan warna icon yang diturunkan opacity-nya
        .background(Color.infoIconBackground.opacity(0.12))
        .cornerRadius(20)
    }
}

#Preview {
    TipsBanner(text: "Vitamin C works best in the morning to protect your skin from UV damage.")
        .padding()
        .background(Color.themeBackground)
}
