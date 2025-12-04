//
//  SectionHeader.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 04/12/2025.
//

import SwiftUI

struct SectionHeader: View {
    let title: String
    let onEdit: () -> Void
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 20, weight: .bold))
            
            Spacer()
            
            Button(action: onEdit) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color(UIColor.systemGroupedBackground))
    }
}

#Preview {
    SectionHeader(title: "Information personnelles", onEdit: {})
}
