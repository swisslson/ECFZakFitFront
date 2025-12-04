//
//  EmptyStateView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 04/12/2025.
//

import SwiftUI

/// Vue d'état vide réutilisable
struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.5))
            
            Text(title)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(message)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            if let actionTitle = actionTitle, let action = action {
                Button(action: action) {
                    Label(actionTitle, systemImage: "plus.circle.fill")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 32)
                .padding(.top, 8)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(UIColor.systemGroupedBackground))
    }
}

/// Extension pour les cas d'usage courants
extension EmptyStateView {
    /// État vide pour les activités
    static func activities(onCreate: @escaping () -> Void) -> EmptyStateView {
        EmptyStateView(
            icon: "figure.run.circle",
            title: "Aucune activité",
            message: "Commencez par ajouter votre première activité pour suivre vos progrès",
            actionTitle: "Créer une activité",
            action: onCreate
        )
    }
    
    /// État vide pour les repas
    static func meals(onCreate: @escaping () -> Void) -> EmptyStateView {
        EmptyStateView(
            icon: "fork.knife.circle",
            title: "Aucun repas",
            message: "Ajoutez vos repas pour suivre votre nutrition quotidienne",
            actionTitle: "Créer un repas",
            action: onCreate
        )
    }
    
    /// État vide pour les résultats de recherche
    static func searchResults(query: String) -> EmptyStateView {
        EmptyStateView(
            icon: "magnifyingglass",
            title: "Aucun résultat",
            message: "Aucun résultat trouvé pour \"\(query)\""
        )
    }
    
    /// État vide pour les données vides
    static func noData(title: String, message: String) -> EmptyStateView {
        EmptyStateView(
            icon: "tray",
            title: title,
            message: message
        )
    }
}

#Preview("Activities") {
    EmptyStateView.activities(onCreate: { print("Create") })
}

#Preview("Meals") {
    EmptyStateView.meals(onCreate: { print("Create") })
}

#Preview("Search Results") {
    EmptyStateView.searchResults(query: "Pizza")
}

#Preview("No Data") {
    EmptyStateView.noData(
        title: "Aucune donnée",
        message: "Les données s'afficheront ici une fois disponibles"
    )
}
