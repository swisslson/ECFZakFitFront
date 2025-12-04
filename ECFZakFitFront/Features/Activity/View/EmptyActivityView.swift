//
//  EmptyActivityView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 04/12/2025.
//
import SwiftUI


struct EmptyActivityView: View {
    @Bindable var viewModel: ActivityViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "figure.run.circle")
                .font(.system(size: 60))
                .foregroundStyle(.gray)
            
            Text("Aucune activité aujourd'hui")
                .font(.headline)
                .foregroundStyle(.secondary)
            
            Text("Commencez par ajouter votre première activité")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            
            Button {
                viewModel.showCreateActivity = true
            } label: {
                Label("Créer une activité", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(.blue)
                    .cornerRadius(12)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}

