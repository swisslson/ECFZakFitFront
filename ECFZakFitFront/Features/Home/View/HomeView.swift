//
//  HomeView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 01/12/2025.
//

import SwiftUI

struct HomeView: View {
    @State private var viewModel: HomeViewModel
    
    init(auth: AuthViewModel, objectiveVM: ObjectiveViewModel) {
        self._viewModel = State(initialValue: HomeViewModel(auth: auth, objectiveVM: objectiveVM))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // En-tête de bienvenue
                    WelcomeHeader(viewModel: viewModel)
                    
                    // Date du jour
                    DateBanner(viewModel: viewModel)
                    
                    // Récapitulatif calories et activité
                    DailySummarySection(viewModel: viewModel)
                    
                    // Repas du jour
                    TodayMealsHomeSection(viewModel: viewModel)
                    
                    // Activités récentes
                    TodayActivitiesHomeSection(viewModel: viewModel)
                    
                    Spacer(minLength: 40)
                }
                .padding()
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .task {
                await viewModel.objectiveVM.loadCurrentObjectives()
                await viewModel.loadTodayData()
            }
            .refreshable {
                await viewModel.loadTodayData()
            }
            .overlay {
                if viewModel.isLoading {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                    ProgressView()
                        .scaleEffect(1.5)
                }
            }
        }
    }
}

// MARK: - Welcome Header
struct WelcomeHeader: View {
    @Bindable var viewModel: HomeViewModel
    
    var body: some View {
        HStack(spacing: 16) {
            // Avatar
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 60, height: 60)
                
                Text(viewModel.auth.currentUser?.firstName.prefix(1).uppercased() ?? "U")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            // Greeting
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.getGreeting())
                    .font(.title3)
                    .foregroundColor(.secondary)
                
                Text(viewModel.auth.currentUser?.firstName ?? "Utilisateur")
                    .font(.title)
                    .fontWeight(.bold)
            }
            
            Spacer()
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
    }
}

// MARK: - Date Banner
struct DateBanner: View {
    @Bindable var viewModel: HomeViewModel
    
    var body: some View {
        HStack {
            Image(systemName: "calendar")
                .font(.title3)
                .foregroundColor(.blue)
            
            Text(viewModel.getCurrentDateFormatted())
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Spacer()
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
    }
}

// MARK: - Daily Summary Section
struct DailySummarySection: View {
    @Bindable var viewModel: HomeViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Récapitulatif du jour")
                .font(.title2)
                .fontWeight(.bold)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 12) {
                // Calories brûlées
                if let caloriesObjective = viewModel.objectiveVM.getObjectiveValue(for: .caloric) {
                    ProgressCard(
                        icon: "flame.fill",
                        title: "Calories brûlées",
                        current: viewModel.totalCaloriesBurned,
                        target: caloriesObjective,
                        unit: "kcal",
                        color: .orange,
                        progress: viewModel.caloriesBurnedProgress
                    )
                } else {
                    SimpleStatCard(
                        icon: "flame.fill",
                        title: "Calories brûlées",
                        value: "\(viewModel.totalCaloriesBurned)",
                        unit: "kcal",
                        color: .orange
                    )
                }
                
                // Temps d'activité
                if let activityObjective = viewModel.objectiveVM.getObjectiveValue(for: .activity) {
                    ProgressCard(
                        icon: "figure.run",
                        title: "Temps d'activité",
                        current: viewModel.totalActivityMinutes,
                        target: activityObjective,
                        unit: "min",
                        color: .blue,
                        progress: viewModel.activityProgress
                    )
                } else {
                    SimpleStatCard(
                        icon: "figure.run",
                        title: "Temps d'activité",
                        value: "\(viewModel.totalActivityMinutes)",
                        unit: "min",
                        color: .blue
                    )
                }
            }
        }
    }
}

// MARK: - Progress Card
struct ProgressCard: View {
    let icon: String
    let title: String
    let current: Int
    let target: Int
    let unit: String
    let color: Color
    let progress: Double
    
    var body: some View {
        VStack(spacing: 12) {
            // En-tête
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                
                Text(title)
                    .font(.headline)
                
                Spacer()
                
                Text("\(Int(progress * 100))%")
                    .font(.headline)
                    .foregroundColor(color)
            }
            
            // Valeurs
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(current)")
                    .font(.system(size: 32, weight: .bold))
                
                Text("/ \(target) \(unit)")
                    .font(.title3)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // Barre de progression
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 8)
                        .cornerRadius(4)
                    
                    Rectangle()
                        .fill(color)
                        .frame(width: geo.size.width * progress, height: 8)
                        .cornerRadius(4)
                }
            }
            .frame(height: 8)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
    }
}

// MARK: - Simple Stat Card
struct SimpleStatCard: View {
    let icon: String
    let title: String
    let value: String
    let unit: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title)
                .foregroundColor(color)
                .frame(width: 50)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(value)
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text(unit)
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
    }
}

// MARK: - Today Meals Home Section
struct TodayMealsHomeSection: View {
    @Bindable var viewModel: HomeViewModel
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Repas du jour")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
                
                Text("\(viewModel.todayMeals.count) repas")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            if viewModel.todayMeals.isEmpty {
                EmptyHomeMealsView()
            } else {
                ForEach(viewModel.todayMeals.prefix(3)) { meal in
                    HomeMealCard(meal: meal)
                }
                
                if viewModel.todayMeals.count > 3 {
                    Text("+ \(viewModel.todayMeals.count - 3) autre(s) repas")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 4)
                }
            }
        }
    }
}

// MARK: - Home Meal Card
struct HomeMealCard: View {
    let meal: AllMealDTO
    
    var body: some View {
        HStack(spacing: 12) {
            // Icône
            Image(systemName: meal.typeOfMeal.icon)
                .font(.title2)
                .foregroundColor(.green)
                .frame(width: 50, height: 50)
                .background(Color.green.opacity(0.1))
                .cornerRadius(12)
            
            // Infos
            VStack(alignment: .leading, spacing: 4) {
                Text(meal.nameOfMeal)
                    .font(.headline)
                
                Text(meal.typeOfMeal.displayName)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Calories
            VStack(alignment: .trailing, spacing: 2) {
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .font(.caption)
                        .foregroundColor(.orange)
                    
                    Text(String(format: "%.0f", meal.totalcalories))
                        .font(.headline)
                }
                
                Text("kcal")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
    }
}

// MARK: - Empty Home Meals View
struct EmptyHomeMealsView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "fork.knife.circle")
                .font(.system(size: 40))
                .foregroundColor(.gray.opacity(0.5))
            
            Text("Aucun repas enregistré")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Text("Ajoutez votre premier repas dans l'onglet Nutrition")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white)
        .cornerRadius(12)
    }
}

// MARK: - Today Activities Home Section
struct TodayActivitiesHomeSection: View {
    @Bindable var viewModel: HomeViewModel
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Activités récentes")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
                
                Text("\(viewModel.todayActivities.count) activités")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            if viewModel.todayActivities.isEmpty {
                EmptyHomeActivitiesView()
            } else {
                ForEach(viewModel.todayActivities.prefix(3)) { activity in
                    HomeActivityCard(activity: activity)
                }
                
                if viewModel.todayActivities.count > 3 {
                    Text("+ \(viewModel.todayActivities.count - 3) autre(s) activité(s)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 4)
                }
            }
        }
    }
}

// MARK: - Home Activity Card
struct HomeActivityCard: View {
    let activity: AllActivityDTO
    
    var body: some View {
        HStack(spacing: 12) {
            // Icône
            Image(systemName: activity.type.name.icon)
                .font(.title2)
                .foregroundColor(.blue)
                .frame(width: 50, height: 50)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(12)
            
            // Infos
            VStack(alignment: .leading, spacing: 4) {
                Text(activity.name ?? "Activité")
                    .font(.headline)
                
                Text(activity.type.name.displayName)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Durée et calories
            VStack(alignment: .trailing, spacing: 4) {
                if let duration = activity.duration {
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.caption)
                            .foregroundColor(.blue)
                        
                        Text("\(duration) min")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                    }
                }
                
                if let calories = activity.caloriesBurned {
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .font(.caption)
                            .foregroundColor(.orange)
                        
                        Text("\(calories) kcal")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
    }
}

// MARK: - Empty Home Activities View
struct EmptyHomeActivitiesView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "figure.run.circle")
                .font(.system(size: 40))
                .foregroundColor(.gray.opacity(0.5))
            
            Text("Aucune activité enregistrée")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Text("Ajoutez votre première activité dans l'onglet Fitness")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white)
        .cornerRadius(12)
    }
}

#Preview {
    HomeView(auth: AuthViewModel(), objectiveVM: ObjectiveViewModel(auth: AuthViewModel()))
}
