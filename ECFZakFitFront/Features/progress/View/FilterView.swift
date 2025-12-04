//
//  FilterView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 03/12/2025.
//

import SwiftUI

struct FilterView: View {
    @Bindable var viewModel: ProgressViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                // Section Thèmes
                Section {
                    Picker("Type de contenu", selection: $viewModel.selectedFilterType) {
                        ForEach(ProgressFilterType.allCases, id: \.self) { type in
                            HStack {
                                Image(systemName: type.icon)
                                Text(type.displayName)
                            }
                            .tag(type)
                        }
                    }
                    .pickerStyle(.inline)
                } header: {
                    Text("Filtrer par thème")
                } footer: {
                    Text("Choisissez le type de données à afficher")
                }
                
                // Section Dates
                Section {
                    Toggle("Utiliser une période personnalisée", isOn: $viewModel.useCustomDates)
                    
                    if viewModel.useCustomDates {
                        DatePicker(
                            "Date de début",
                            selection: $viewModel.customStartDate,
                            displayedComponents: .date
                        )
                        .datePickerStyle(.compact)
                        
                        DatePicker(
                            "Date de fin",
                            selection: $viewModel.customEndDate,
                            displayedComponents: .date
                        )
                        .datePickerStyle(.compact)
                    } else {
                        Picker("Période", selection: $viewModel.selectedPeriod) {
                            ForEach(ProgressPeriod.allCases, id: \.self) { period in
                                Text(period.displayName).tag(period)
                            }
                        }
                    }
                } header: {
                    Text("Période")
                } footer: {
                    if viewModel.useCustomDates {
                        Text("Sélectionnez une période personnalisée")
                    } else {
                        Text("Choisissez entre hebdomadaire ou mensuel")
                    }
                }
                
                // Section Aperçu
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Filtres actifs", systemImage: "info.circle")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.blue)
                        
                        Divider()
                        
                        FilterSummaryRow(
                            label: "Type",
                            value: viewModel.selectedFilterType.displayName
                        )
                        
                        FilterSummaryRow(
                            label: "Période",
                            value: viewModel.useCustomDates
                                ? "Personnalisée"
                                : viewModel.selectedPeriod.displayName
                        )
                        
                        if viewModel.useCustomDates {
                            FilterSummaryRow(
                                label: "Du",
                                value: viewModel.customStartDate.toDisplayString()
                            )
                            
                            FilterSummaryRow(
                                label: "Au",
                                value: viewModel.customEndDate.toDisplayString()
                            )
                        }
                    }
                } header: {
                    Text("Aperçu")
                }
                
                // Section Actions
                Section {
                    Button(action: {
                        viewModel.resetFilter()
                        dismiss()
                    }) {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                            Text("Réinitialiser les filtres")
                        }
                        .frame(maxWidth: .infinity)
                        .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Filtres")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Appliquer") {
                        viewModel.applyFilter()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

// MARK: - Filter Summary Row

struct FilterSummaryRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(.gray)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 14, weight: .medium))
        }
    }
}

#Preview {
    FilterView(viewModel: ProgressViewModel(auth: AuthViewModel()))
}
