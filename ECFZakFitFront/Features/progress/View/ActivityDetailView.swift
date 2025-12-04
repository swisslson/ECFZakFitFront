//
//  ActivityDetailView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 03/12/2025.
//

import SwiftUI

struct ActivityDetailView: View {
    let activity: AllActivityDTO
    @Environment(\.dismiss) var dismiss
    
    private var dateString: String {
        guard let date = activity.date else { return "Date inconnue" }
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter.string(from: date)
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // En-tête avec icône
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(Color.blue.opacity(0.15))
                                .frame(width: 100, height: 100)
                            
                            Image(systemName: activity.type.name.icon)
                                .font(.system(size: 50))
                                .foregroundColor(.blue)
                        }
                        
                        Text(activity.name ?? "Activité")
                            .font(.system(size: 24, weight: .bold))
                        
                        Text(activity.type.name.displayName)
                            .font(.system(size: 16))
                            .foregroundColor(.gray)
                        
                        Text(dateString)
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
                    
                    // Informations principales
                    VStack(spacing: 16) {
                        Text("Détails de l'activité")
                            .font(.system(size: 18, weight: .bold))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        VStack(spacing: 12) {
                            // Durée
                            if let duration = activity.duration {
                                DetailRow(
                                    icon: "clock.fill",
                                    iconColor: .purple,
                                    label: "Durée",
                                    value: "\(duration) minutes"
                                )
                            }
                            
                            // Calories brûlées
                            if let calories = activity.caloriesBurned {
                                DetailRow(
                                    icon: "flame.fill",
                                    iconColor: .orange,
                                    label: "Calories brûlées",
                                    value: "\(calories) kcal"
                                )
                            }
                            
                            // Type d'activité
                            DetailRow(
                                icon: "tag.fill",
                                iconColor: .blue,
                                label: "Type d'activité",
                                value: activity.type.name.displayName
                            )
                        }
                    }
                    .padding(20)
                    .background(Color.white)
                    .cornerRadius(16)
                    
                    // Statistiques calculées
                    if let duration = activity.duration,
                       let calories = activity.caloriesBurned,
                       duration > 0 {
                        VStack(spacing: 16) {
                            Text("Statistiques")
                                .font(.system(size: 18, weight: .bold))
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            VStack(spacing: 12) {
                                StatRow(
                                    label: "Calories par minute",
                                    value: String(format: "%.1f kcal/min", Double(calories) / Double(duration))
                                )
                                
                                StatRow(
                                    label: "Intensité",
                                    value: intensityLevel(caloriesPerMinute: Double(calories) / Double(duration))
                                )
                            }
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(16)
                    }
                    
                    Spacer(minLength: 40)
                }
                .padding(20)
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fermer") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    // MARK: - Helper Functions
    
    private func intensityLevel(caloriesPerMinute: Double) -> String {
        switch caloriesPerMinute {
        case 0..<5:
            return "Légère 💤"
        case 5..<10:
            return "Modérée 🚶"
        case 10..<15:
            return "Intense 🏃"
        default:
            return "Très intense 🔥"
        }
    }
}

// MARK: - Detail Row Component

struct DetailRow: View {
    let icon: String
    let iconColor: Color
    let label: String
    let value: String
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.15))
                    .frame(width: 44, height: 44)
                
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(iconColor)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
                
                Text(value)
                    .font(.system(size: 16, weight: .semibold))
            }
            
            Spacer()
        }
        .padding(12)
        .background(Color(UIColor.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Stat Row Component

struct StatRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 15))
                .foregroundColor(.gray)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 15, weight: .semibold))
        }
        .padding(16)
        .background(Color(UIColor.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    ActivityDetailView(
        activity: AllActivityDTO(
            id: UUID(),
            type: TypeOfActivityDTO(
                id: UUID(),
                name: .cardio
            ),
            duration: 45,
            caloriesBurned: 350,
            name: "Course matinale",
            date: Date()
        )
    )
}
