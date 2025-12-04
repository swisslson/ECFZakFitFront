//
//  PersonalInfoSectionView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 02/12/2025.
//

import SwiftUI

struct PersonalInfoSectionView: View {
    let user: UtilisateurDTO
    let onEdit: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            // En-tête avec flèche
            SectionHeader(title: "Information personnelles", onEdit: onEdit)
            
            // Grille 2x2
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    // Taille
                    InfoCard(
                        icon: "ruler",
                        iconColor: .blue,
                        value: user.size != nil ? "\(user.size!) cm" : "--",
                        label: "Taille"
                    )
                    
                    // Poids
                    InfoCard(
                        icon: "scalemass",
                        iconColor: .green,
                        value: user.weight != nil ? "\(user.weight!) kg" : "--",
                        label: "Poids"
                    )
                }
                
                HStack(spacing: 12) {
                    // Âge
                    InfoCard(
                        icon: "calendar",
                        iconColor: .purple,
                        value: user.yearOfBirth != nil ? "\(2024 - user.yearOfBirth!) ans" : "--",
                        label: "Âge"
                    )
                    
                    // Genre
                    InfoCard(
                        icon: user.gender == .woman ? "person.fill" : "person.fill",
                        iconColor: .orange,
                        value: user.genderText,
                        label: "Genre"
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 20)
            .background(Color.white)
        }
    }
}

#Preview {
    PersonalInfoSectionView(
        user: UtilisateurDTO(
            id: UUID(),
            email: "test@example.com",
            firstName: "John",
            lastName: "Doe",
            yearOfBirth: 1996,
            size: 170,
            weight: 70,
            gender: .woman,
            frequencyOfActivity: 3,
            preferredFoodType: nil,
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
