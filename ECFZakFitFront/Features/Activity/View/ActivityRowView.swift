//
//  Untitled.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 04/12/2025.
//
import SwiftUI

struct ActivityRowView: View {
    let activity: AllActivityDTO
    
    var body: some View {
        HStack(spacing: 16) {
            // Icône
            Image(systemName: activity.type.name.icon)
                .font(.title2)
                .foregroundStyle(.white)
                .frame(width: 50, height: 50)
                .background(.blue)
                .cornerRadius(12)
            
            // Infos
            VStack(alignment: .leading, spacing: 4) {
                Text(activity.name ?? "Activité")
                    .font(.headline)
                Text(activity.type.name.displayName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                if let date = activity.date {
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.caption2)
                        Text(date.toRelativeDateTimeString())
                            .font(.caption)
                    }
                    .foregroundStyle(.secondary)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.caption)
                    Text("\(activity.duration ?? 0) min")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .font(.caption)
                        .foregroundStyle(.orange)
                    Text("\(activity.caloriesBurned ?? 0) kcal")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 3, x: 0, y: 2)
    }
}
