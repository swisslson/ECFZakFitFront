//
//  IntakeCard.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 04/12/2025.
//

import SwiftUI

struct IntakeCard: View {
    let icon: String
    let iconColor: Color
    let label: String
    let value: String
    let unit: String
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.15))
                    .frame(width: 50, height: 50)
                
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(iconColor)
            }
            
            Text(label)
                .font(.system(size: 13))
                .foregroundColor(.gray)
            
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 20, weight: .bold))
                Text(unit)
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color(UIColor.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    IntakeCard(
        icon: "flame.fill",
        iconColor: .blue,
        label: "calories",
        value: "2200",
        unit: "kcal"
    )
    .padding()
}
