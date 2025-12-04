//
//  ProfileHeaderView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 02/12/2025.
//

import SwiftUI

struct ProfileHeaderView: View {
    let user: UtilisateurDTO
    
    var body: some View {
        VStack(spacing: 8) {
            Text("\(user.firstName) \(user.lastName)")
                .font(.system(size: 28, weight: .bold))
            
            Text(user.email)
                .font(.system(size: 15))
                .foregroundColor(.gray)
            
//            Text("Membre depuis mars 2024")
//                .font(.system(size: 13, weight: .medium))
//                .foregroundColor(.blue)
//                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
        .background(Color.white)
    }
}

// PreviewHelpers.swift)
// #Preview { ProfileHeaderView(user: .preview) }

#Preview {
    ProfileHeaderView(
        user: UtilisateurDTO(
            id: UUID(),
            email: "sebastien.ledev@gmail.com",
            firstName: "Sebastien",
            lastName: "ledev",
            yearOfBirth: nil,
            size: nil,
            weight: nil,
            gender: nil,
            frequencyOfActivity: nil,
            preferredFoodType: nil,
            bmr: nil,
            typeOfDailyActivity: nil,
            calorieDaily: nil,
            proteinDaily: nil,
            lipidDaily: nil,
            carbohydrateDaily: nil,
            objectivePersonal: nil
        )
    )
}
