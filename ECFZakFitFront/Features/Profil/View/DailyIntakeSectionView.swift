//
//  DailyIntakeSectionView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 02/12/2025.
//

import SwiftUI

struct DailyIntakeSectionView: View {
    let user: UtilisateurDTO
    let onEdit: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            // En-tête
            SectionHeader(title: "apport quotidien :", onEdit: onEdit)
            
            // Grille 2x2 des apports
            VStack(spacing: 16) {
                HStack(spacing: 16) {
                    // Calories
                    IntakeCard(
                        icon: "flame.fill",
                        iconColor: .blue,
                        label: "calories",
                        value: user.calorieDaily != nil ? String(format: "%.0f", user.calorieDaily!) : "--",
                        unit: "kcal"
                    )
                    
                    // Protéines
                    IntakeCard(
                        icon: "drop.fill",
                        iconColor: .red,
                        label: "proteines",
                        value: user.proteinDaily != nil ? String(format: "%.1f", user.proteinDaily!) : "--",
                        unit: "gr"
                    )
                }
                
                HStack(spacing: 16) {
                    // Lipides
                    IntakeCard(
                        icon: "drop.fill",
                        iconColor: .purple,
                        label: "lipides",
                        value: user.lipidDaily != nil ? String(format: "%.1f", user.lipidDaily!) : "--",
                        unit: "gr"
                    )
                    
                    // Glucides
                    IntakeCard(
                        icon: "circle.fill",
                        iconColor: .yellow,
                        label: "glucides",
                        value: user.carbohydrateDaily != nil ? String(format: "%.0f", user.carbohydrateDaily!) : "--",
                        unit: "gr"
                    )
                }
            }
            .padding(20)
            .background(Color.white)
        }
    }
}

#Preview {
    DailyIntakeSectionView(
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
            preferredFoodType: nil,
            bmr: nil,
            typeOfDailyActivity: nil,
            calorieDaily: 2200,
            proteinDaily: 30.2,
            lipidDaily: 5.3,
            carbohydrateDaily: 62,
            objectivePersonal: nil
        ),
        onEdit: { print("Edit tapped") }
    )
}
