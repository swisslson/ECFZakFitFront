//
//  ObjectivesSectionView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 02/12/2025.
//

import SwiftUI

struct ObjectivesSectionView: View {
    @Bindable var viewModel: ObjectiveViewModel
    let onEdit: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            // En-tête
            SectionHeader(title: "Objectifs personnels", onEdit: onEdit)
            
            // Liste des objectifs
            VStack(spacing: 12) {
                // Objectif de poids
                ObjectiveRow(
                    icon: "target",
                    iconColor: .blue,
                    title: "Objectif de poids",
                    subtitle: "perte de poids",
                    value: viewModel.getObjectiveValue(for: .weight) != nil
                        ? "\(viewModel.getObjectiveValue(for: .weight)!) kg"
                        : "-- kg",
                    valueColor: .blue,
                    progress: 0.6
                )
                ObjectiveRow(
                                    icon: "calendar",
                                    iconColor: .purple,
                                    title: "Fréquence d'activité",
                                    subtitle: "séances par semaine",
                                    value: viewModel.auth.currentUser?.frequencyOfActivity != nil
                                        ? "\(viewModel.auth.currentUser!.frequencyOfActivity!) séances"
                                        : "-- séances",
                                    valueColor: .purple,
                                    progress: 0.0 // Pas de progression pour la fréquence
                                )
                
                // Objectif calorique
                ObjectiveRow(
                    icon: "fork.knife",
                    iconColor: .green,
                    title: "Objectif calorique",
                    subtitle: "par jour",
                    value: viewModel.getObjectiveValue(for: .caloric) != nil
                        ? "\(viewModel.getObjectiveValue(for: .caloric)!) kcal"
                        : "-- kcal",
                    valueColor: .green,
                    progress: 0.7
                )
                
                // Objectif activité
                ObjectiveRow(
                    icon: "dumbbell",
                    iconColor: .orange,
                    title: "Objectif activité",
                    subtitle: "par jour",
                    value: viewModel.getObjectiveValue(for: .activity) != nil
                        ? "\(viewModel.getObjectiveValue(for: .activity)!) min"
                        : "-- min",
                    valueColor: .orange,
                    progress: 0.5
                )
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 20)
            .background(Color.white)
        }
    }
}

#Preview {
    ObjectivesSectionView(
        viewModel: ObjectiveViewModel(auth: AuthViewModel()),
        onEdit: { print("Edit tapped") }
    )
}
