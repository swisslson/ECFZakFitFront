//
//  ActivityHomeView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 02/12/2025.
//

import SwiftUI

struct ActivityHomeView: View {
    @Bindable var viewModel: ActivityViewModel
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // En-tête avec date
                    DateHeaderView(date: viewModel.getCurrentDateFormatted())
                    
                    // Statistiques du jour
                    DailyStatsSection(viewModel: viewModel)
                    
                    // Fréquence des activités
                    ActivityFrequencySection(viewModel: viewModel)
                    
                    if !viewModel.filteredActivities.isEmpty {
                        VStack(spacing: 12) {
                            HStack {
                                Text("Résultats filtrés")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                Spacer()
                            }
                            
                            ForEach(viewModel.filteredActivities) { activity in
                                ActivityRowView(activity: activity)
                            }
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }
                    TodayActivitiesSection(viewModel: viewModel)
                }
                .padding()
            }
            .navigationTitle("Mes Activités")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        viewModel.showCreateActivity = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.blue)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        viewModel.showFilters = true
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                            .font(.title2)
                            .foregroundStyle(.blue)
                    }
                }
            }
            .sheet(isPresented: $viewModel.showCreateActivity) {
                CreateActivityView(viewModel: viewModel)
            }
            .sheet(isPresented: $viewModel.showFilters) {
                FilterActivitiesView(viewModel: viewModel)
            }
            .task {
                await viewModel.loadTodayActivities()
                await viewModel.objectiveVM.loadCurrentObjectives()
            }
            .refreshable {
                await viewModel.loadTodayActivities()
            }
        }
    }
}

// MARK: - Date Header
struct DateHeaderView: View {
    let date: String
    
    var body: some View {
        HStack {
            Image(systemName: "calendar")
                .font(.title2)
                .foregroundStyle(.blue)
            
            Text(date)
                .font(.headline)
                .foregroundStyle(.primary)
            
            Spacer()
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Daily Stats Section
struct DailyStatsSection: View {
    @Bindable var viewModel: ActivityViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Objectifs du jour")
                .font(.title2)
                .fontWeight(.bold)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 16) {
                // Calories
                if let caloriesObjective = viewModel.objectiveVM.getObjectiveValue(for: .caloric) {
                    ObjectiveCard(
                        icon: "flame.fill",
                        title: "Calories",
                        current: viewModel.totalCaloriesToday,
                        target: caloriesObjective,
                        unit: "kcal",
                        color: .orange,
                        progress: viewModel.caloriesProgress
                    )
                }
                
                // Activité
                if let activityObjective = viewModel.objectiveVM.getObjectiveValue(for: .activity) {
                    ObjectiveCard(
                        icon: "figure.run",
                        title: "Activité",
                        current: viewModel.totalMinutesToday,
                        target: activityObjective,
                        unit: "min",
                        color: .green,
                        progress: viewModel.activityProgress
                    )
                }
            }
            
            // Nombre d'activités
            HStack {
                Image(systemName: "list.bullet.clipboard")
                    .foregroundStyle(.blue)
                
                Text("\(viewModel.activityCount) activité\(viewModel.activityCount > 1 ? "s" : "") aujourd'hui")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                Spacer()
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(10)
        }
    }
}

// MARK: - Objective Card
struct ObjectiveCard: View {
    let icon: String
    let title: String
    let current: Int
    let target: Int
    let unit: String
    let color: Color
    let progress: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(color)
                
                Spacer()
                
                Text("\(Int(progress * 100))%")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
            }
            
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            
            Text("\(current) / \(target)")
                .font(.title3)
                .fontWeight(.bold)
            
            Text(unit)
                .font(.caption2)
                .foregroundStyle(.secondary)
            
            ProgressView(value: progress)
                .tint(color)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

// MARK: - Activity Frequency Section
struct ActivityFrequencySection: View {
    @Bindable var viewModel: ActivityViewModel
    
    var body: some View {
        if !viewModel.activityFrequency.isEmpty {
            VStack(spacing: 12) {
                Text("Fréquence des activités")
                    .font(.title2)
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(Array(viewModel.activityFrequency.keys.sorted(by: { $0.displayName < $1.displayName })), id: \.self) { type in
                        FrequencyCard(
                            type: type,
                            count: viewModel.activityFrequency[type] ?? 0
                        )
                    }
                }
            }
        }
    }
}

// MARK: - Frequency Card
struct FrequencyCard: View {
    let type: NameOfActivity
    let count: Int
    
    var body: some View {
        HStack {
            Image(systemName: type.icon)
                .font(.title3)
                .foregroundStyle(.blue)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(type.displayName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text("\(count)x")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

