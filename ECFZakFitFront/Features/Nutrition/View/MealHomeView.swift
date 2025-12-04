//
//  MealHomeView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 02/12/2025.
//

import SwiftUI

struct MealHomeView: View {
    @Bindable var viewModel: NutritionViewModel
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // En-tête avec date
                    DateHeaderView(date: getCurrentDateFormatted())
                    
                    // Comparaison apports/objectifs
                    DailyNutritionComparisonView(viewModel: viewModel)
                    
                    // Liste des repas du jour
                    TodayMealsSection(viewModel: viewModel)
                }
                .padding()
            }
            .navigationTitle("Nutrition")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        viewModel.showCreateMeal = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.green)
                    }
                }
            }
            .sheet(isPresented: $viewModel.showCreateMeal) {
                CreateMealView(viewModel: viewModel)
            }
            .sheet(item: $viewModel.selectedMealForDetail) { meal in
                MealDetailView(meal: meal)
            }
            .task {
                await viewModel.loadTodayMeals()
                await viewModel.loadAvailableFoods()
            }
            .refreshable {
                await viewModel.loadTodayMeals()
            }
        }
    }
    
    func getCurrentDateFormatted() -> String {
        DateFormatter.frenchDate.string(from: Date()).capitalized
    }
}
