//
//  FilterActivitiesView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 02/12/2025.
//

import SwiftUI

struct FilterActivitiesView: View {
    @Environment(\.dismiss) var dismiss
    @Bindable var viewModel: ActivityViewModel
    
    @State private var localSelectedType: NameOfActivity?
    @State private var localSelectedPeriod: ActivityPeriod?
    @State private var localSortOrder: ActivitySortOrder = .descending
    @State private var localMinDuration: String = ""
    
    var body: some View {
        NavigationStack {
            Form {
                // Section Tri
                Section {
                    Picker("Ordre", selection: $localSortOrder) {
                        ForEach(ActivitySortOrder.allCases, id: \.self) { order in
                            Text(order.displayName).tag(order)
                        }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("Tri par durée")
                }
                
                // Section Type - VERSION CORRIGÉE
                Section {
                    Picker("Type d'activité", selection: $localSelectedType) {
                        Text("Tous les types").tag(nil as NameOfActivity?)
                        ForEach(NameOfActivity.allCases, id: \.self) { type in
                            HStack {
                                Image(systemName: type.icon)
                                Text(type.displayName)
                            }
                            .tag(type as NameOfActivity?)
                        }
                    }
                } header: {
                    Text("Type d'activité")
                }
                
                // Section Période - VERSION CORRIGÉE
                Section {
                    Picker("Période", selection: $localSelectedPeriod) {
                        Text("Pas de filtre").tag(nil as ActivityPeriod?)
                        ForEach(ActivityPeriod.allCases, id: \.self) { period in
                            Text(period.displayName).tag(period as ActivityPeriod?)
                        }
                    }
                } header: {
                    Text("Période")
                }
                
                // Section Durée minimale
                Section {
                    HStack {
                        TextField("0", text: $localMinDuration)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                        
                        Text("minutes")
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("Durée minimale")
                } footer: {
                    Text("Afficher uniquement les activités d'au moins cette durée")
                }
                
                // Résumé des filtres actifs
                if hasActiveFilters {
                    Section {
                        ActiveFiltersView(
                            type: localSelectedType,
                            period: localSelectedPeriod,
                            sortOrder: localSortOrder,
                            minDuration: Int(localMinDuration)
                        )
                    } header: {
                        Text("Filtres actifs")
                    }
                }
                
                // Boutons
                Section {
                    Button {
                        applyFilters()
                    } label: {
                        if viewModel.isLoading {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                        } else {
                            Text("Appliquer les filtres")
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .disabled(viewModel.isLoading)
                    
                    Button(role: .destructive) {
                        resetFilters()
                    } label: {
                        Text("Réinitialiser")
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            .navigationTitle("Filtres")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Annuler") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                loadCurrentFilters()
            }
        }
    }
    
    // MARK: - Computed Properties
    private var hasActiveFilters: Bool {
        localSelectedType != nil ||
        localSelectedPeriod != nil ||
        localSortOrder != .descending ||
        !localMinDuration.isEmpty
    }
    
    // MARK: - Load Current Filters
    private func loadCurrentFilters() {
        localSelectedType = viewModel.selectedType
        localSelectedPeriod = viewModel.selectedPeriod
        localSortOrder = viewModel.selectedSortOrder
        if let minDuration = viewModel.minDuration {
            localMinDuration = String(minDuration)
        }
    }
    
    // MARK: - Apply Filters
    private func applyFilters() {
        viewModel.selectedType = localSelectedType
        viewModel.selectedPeriod = localSelectedPeriod
        viewModel.selectedSortOrder = localSortOrder
        viewModel.minDuration = Int(localMinDuration)
        
        Task {
            await viewModel.filterActivities()
            dismiss()
        }
    }
    
    // MARK: - Reset Filters
    private func resetFilters() {
        localSelectedType = nil
        localSelectedPeriod = nil
        localSortOrder = .descending
        localMinDuration = ""
        viewModel.selectedType = nil
        viewModel.selectedPeriod = nil
        viewModel.selectedSortOrder = .descending
        viewModel.minDuration = nil
        viewModel.filteredActivities = []
        dismiss()
    }
}

// MARK: - Active Filters View
struct ActiveFiltersView: View {
    let type: NameOfActivity?
    let period: ActivityPeriod?
    let sortOrder: ActivitySortOrder
    let minDuration: Int?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let type = type {
                FilterChip(icon: type.icon, label: type.displayName)
            }
            
            if let period = period {
                FilterChip(icon: "calendar", label: period.displayName)
            }
            
            if sortOrder != .descending {
                FilterChip(icon: "arrow.up.arrow.down", label: sortOrder.displayName)
            }
            
            if let minDuration = minDuration, minDuration > 0 {
                FilterChip(icon: "clock", label: "Min. \(minDuration) min")
            }
        }
    }
}

// MARK: - Filter Chip
struct FilterChip: View {
    let icon: String
    let label: String
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
            Text(label)
                .font(.subheadline)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(.blue.opacity(0.1))
        .foregroundStyle(.blue)
        .cornerRadius(16)
    }
}

// MARK: - Filtered Activities View
struct FilteredActivitiesView: View {
    @Bindable var viewModel: ActivityViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView()
                } else if viewModel.filteredActivities.isEmpty {
                    EmptyFilteredView()
                } else {
                    List(viewModel.filteredActivities) { activity in
                        ActivityRowView(activity: activity)
                            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                            .listRowSeparator(.hidden)
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Résultats")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Fermer") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        viewModel.showFilters = true
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                }
            }
        }
    }
}

// MARK: - Empty Filtered View
struct EmptyFilteredView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 60))
                .foregroundStyle(.gray)
            
            Text("Aucun résultat")
                .font(.headline)
                .foregroundStyle(.secondary)
            
            Text("Aucune activité ne correspond à vos critères")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

// MARK: - Preview
#Preview {
    FilterActivitiesView(
        viewModel: ActivityViewModel(
            auth: AuthViewModel(),
            objectiveVM: ObjectiveViewModel(auth: AuthViewModel())
        )
    )
}
