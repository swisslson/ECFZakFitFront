//
//  ProgressViewTab.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 01/12/2025.
//

import SwiftUI

struct ProgressViewTab: View {
    @State private var viewModel: ProgressViewModel
    
    init(auth: AuthViewModel) {
        self._viewModel = State(initialValue: ProgressViewModel(auth: auth))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Toggle Hebdomadaire/Mensuel
                    PeriodToggleView(viewModel: viewModel)
                    
                    // Bouton Filtrer
                    FilterButtonView(viewModel: viewModel)
                    
                    // Affichage de la période
                    PeriodDisplayView(viewModel: viewModel)
                    
                    // Section Totaux
                    if let totals = viewModel.totals {
                        TotalsSectionView(totals: totals)
                    }
                    
                    // Section Statistiques (activités/repas préférés)
                    if let stats = viewModel.stats {
                        StatsSectionView(stats: stats)
                    }
                    
                    // Récapitulatif journalier
                    DailySummaryListView(viewModel: viewModel)
                    
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Progression")
                        .font(.system(size: 20, weight: .bold))
                }
            }
            .task {
                await viewModel.loadData()
            }
            .overlay {
                if viewModel.isLoading {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                    ProgressView()
                        .scaleEffect(1.5)
                }
            }
            .sheet(isPresented: $viewModel.showFilterSheet) {
                FilterView(viewModel: viewModel)
            }
            .sheet(item: $viewModel.selectedActivity) { activity in
                ActivityDetailView(activity: activity)
            }
            .sheet(item: $viewModel.selectedMeal) { meal in
                ProgressMealDetailView(meal: meal)
            }
        }
    }
}

// MARK: - Period Toggle View

struct PeriodToggleView: View {
    @Bindable var viewModel: ProgressViewModel
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(ProgressPeriod.allCases, id: \.self) { period in
                Button(action: {
                    if viewModel.selectedPeriod != period {
                        viewModel.selectedPeriod = period
                        viewModel.useCustomDates = false
                        Task {
                            await viewModel.loadData()
                        }
                    }
                }) {
                    Text(period.displayName)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(viewModel.selectedPeriod == period ? .white : .black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(
                            viewModel.selectedPeriod == period
                                ? Color.blue
                                : Color.white
                        )
                }
            }
        }
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
    }
}

// MARK: - Filter Button View

struct FilterButtonView: View {
    @Bindable var viewModel: ProgressViewModel
    
    var body: some View {
        Button(action: {
            viewModel.showFilterSheet = true
        }) {
            HStack {
                Image(systemName: "line.3.horizontal.decrease.circle")
                    .font(.system(size: 18))
                
                Text("Filtrer par")
                    .font(.system(size: 16, weight: .medium))
                
                Spacer()
                
                // Badge pour indiquer les filtres actifs
                if viewModel.selectedFilterType != .both || viewModel.useCustomDates {
                    Circle()
                        .fill(Color.blue)
                        .frame(width: 8, height: 8)
                }
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundColor(.black)
            .padding(16)
            .background(Color.white)
            .cornerRadius(12)
        }
    }
}

// MARK: - Period Display View

struct PeriodDisplayView: View {
    @Bindable var viewModel: ProgressViewModel
    
    var body: some View {
        VStack(spacing: 8) {
            Text(viewModel.periodText)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.gray)
            
            Text(viewModel.dateRangeText)
                .font(.system(size: 16, weight: .semibold))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.white)
        .cornerRadius(12)
    }
}

#Preview {
    ProgressViewTab(auth: AuthViewModel())
}
