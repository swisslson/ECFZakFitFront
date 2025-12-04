//
//  FoodPreferenceSectionView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 02/12/2025.
//

import SwiftUI

struct FoodPreferenceSectionView: View {
    let user: UtilisateurDTO
    let onEdit: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            // En-tête
            SectionHeader(title: "preference alimentaire", onEdit: onEdit)
            
            // Carte préférence
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color.green.opacity(0.1))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 26))
                        .foregroundColor(.green)
                }
                
                Text(user.preferredFoodText)
                    .font(.system(size: 18, weight: .semibold))
                
                Spacer()
            }
            .padding(20)
            .background(Color.white)
        }
    }
}

#Preview {
    FoodPreferenceSectionView(
        user: UtilisateurDTO(
            id: UUID(),
            email: "test@example.com",
            firstName: "John",
            lastName: "Doe",
            yearOfBirth: nil,
            size: nil,
            weight: nil,
            gender: nil,
            frequencyOfActivity: nil,
            preferredFoodType: .vegetarian,
            bmr: nil,
            typeOfDailyActivity: nil,
            calorieDaily: nil,
            proteinDaily: nil,
            lipidDaily: nil,
            carbohydrateDaily: nil,
            objectivePersonal: nil
        ),
        onEdit: { print("Edit tapped") }
    )
}
