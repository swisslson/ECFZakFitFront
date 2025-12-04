//
//  NutritionViewModel.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 02/12/2025.
//

import Foundation
import SwiftUI
import Observation

@Observable
class NutritionViewModel {
    var auth: AuthViewModel
    
    var isLoading = false
    var errorMessage: String?
    var successMessage: String?
    
    var todayMeals: [AllMealDTO] = []
    var availableFoods: [AllFoodDTO] = []
    
    var showCreateMeal = false
    var showCreateFood = false
    var selectedMealForDetail: AllMealDTO?
    
    init(auth: AuthViewModel) {
        self.auth = auth
    }
    
    // MARK: - Computed Properties
    
    var totalCaloriesToday: Double {
        todayMeals.reduce(0) { $0 + $1.totalcalories }
    }
    
    var totalProteinToday: Double {
        todayMeals.reduce(0) { $0 + $1.totalProtein }
    }
    
    var totalLipidToday: Double {
        todayMeals.reduce(0) { $0 + $1.totalLipid }
    }
    
    var totalCarbohydrateToday: Double {
        todayMeals.reduce(0) { $0 + $1.totalCarbohydrate }
    }
    
    var caloriesProgress: Double {
        guard let objective = auth.currentUser?.calorieDaily, objective > 0 else { return 0 }
        return min(totalCaloriesToday / objective, 1.0)
    }
    
    var proteinProgress: Double {
        guard let objective = auth.currentUser?.proteinDaily, objective > 0 else { return 0 }
        return min(totalProteinToday / objective, 1.0)
    }
    
    var lipidProgress: Double {
        guard let objective = auth.currentUser?.lipidDaily, objective > 0 else { return 0 }
        return min(totalLipidToday / objective, 1.0)
    }
    
    var carbohydrateProgress: Double {
        guard let objective = auth.currentUser?.carbohydrateDaily, objective > 0 else { return 0 }
        return min(totalCarbohydrateToday / objective, 1.0)
    }
    
    // MARK: - Data Loading
    
    @MainActor
    func loadTodayMeals() async {
        guard let token = auth.token else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            todayMeals = try await MealService.shared.getTodayMeals(token: token)
        } catch {
            errorMessage = parseError(error)
        }
        
        isLoading = false
    }
    
    @MainActor
    func loadAvailableFoods() async {
        guard let token = auth.token else { return }
        
        do {
            availableFoods = try await FoodService.shared.getAllFoodsForUser(token: token)
        } catch {
            errorMessage = parseError(error)
        }
    }
    
    // MARK: - Meal Management
    
    @MainActor
    func createMeal(name: String, type: TypeOfMeal, ingredients: [MealIngredientCreateDTO]) async {
        guard let token = auth.token else { return }
        
        isLoading = true
        errorMessage = nil
        successMessage = nil
        
        let dto = CreateMealDTO(
            nameOfMeal: name,
            typeOfMeal: type,
            ingredients: ingredients
        )
        
        do {
            _ = try await MealService.shared.createMeal(dto, token: token)
            await loadTodayMeals()
            
            successMessage = "Repas créé avec succès"
            showCreateMeal = false
        } catch {
            errorMessage = parseError(error)
        }
        
        isLoading = false
    }
    
    // MARK: - Food Management
    
    @MainActor
    func createFood(
        name: String,
        category: CategoryFood,
        categoryPreference: UserTypePreferredPowerSupply,
        calories: Double,
        proteins: Double,
        carbohydrates: Double,
        lipids: Double,
        calculationUnit: Int
    ) async {
        guard let token = auth.token else { return }
        
        isLoading = true
        errorMessage = nil
        successMessage = nil
        
        let dto = CreateFoodDTO(
            name: name,
            category: category,
            categoryPreference: categoryPreference,
            foodCalories: calories,
            foodProteins: proteins,
            carbohydrateFromFood: carbohydrates,
            foodLipid: lipids,
            calculationUnit: calculationUnit
        )
        
        do {
            let newFood = try await FoodService.shared.createFood(dto, token: token)
            availableFoods.append(newFood)
            
            successMessage = "Aliment créé avec succès"
            showCreateFood = false
        } catch {
            errorMessage = parseError(error)
        }
        
        isLoading = false
    }
    
    // MARK: - Helpers
    
    func clearMessages() {
        errorMessage = nil
        successMessage = nil
    }
    
    private func parseError(_ error: Error) -> String {
        ErrorHandler.parse(error)
    }
}
