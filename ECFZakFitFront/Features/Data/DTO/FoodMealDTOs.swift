//
//  FoodMealDTOs.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 02/12/2025.
//

import Foundation

// MARK: - Food DTOs

struct CreateFoodDTO: Codable {
    let name: String
    let category: CategoryFood
    let categoryPreference: UserTypePreferredPowerSupply
    let foodCalories: Double
    let foodProteins: Double
    let carbohydrateFromFood: Double
    let foodLipid: Double
    let calculationUnit: Int
}

struct AllFoodDTO: Codable, Identifiable {
    let id: UUID?
    let name: String
    let category: CategoryFood
    let categoryPreference: UserTypePreferredPowerSupply
    let foodCalories: Double
    let foodProteins: Double
    let carbohydrateFromFood: Double
    let foodLipid: Double
    let calculationUnit: Int
}

// MARK: - Meal DTOs

struct CreateMealDTO: Codable {
    let nameOfMeal: String
    let typeOfMeal: TypeOfMeal
    let ingredients: [MealIngredientCreateDTO]
}

struct MealIngredientCreateDTO: Codable {
    let foodID: UUID
    let quantity: Int
}

struct MealIngredientDTO: Codable {
    let foodID: UUID
    let name: String
    let quantity: Int
}

struct AllMealDTO: Codable, Identifiable {
    let id: UUID?
    let nameOfMeal: String
    let typeOfMeal: TypeOfMeal
    let ingredients: [MealIngredientDTO]
    let totalcalories: Double
    let totalProtein: Double
    let totalLipid: Double
    let totalCarbohydrate: Double
    let date: Date?
}

// MARK: - Enums

enum CategoryFood: String, Codable, CaseIterable {
    case vegetable = "vegetable"
    case fruit = "fruit"
    case fish = "fish"
    case meat = "meat"
    case starchy = "starchy"
    case dairy = "dairy"
    case oil = "oil"
    case beverage = "beverage"
    
    var displayName: String {
        switch self {
        case .vegetable: return "Légume"
        case .fruit: return "Fruit"
        case .fish: return "Poisson"
        case .meat: return "Viande"
        case .starchy: return "Féculent"
        case .dairy: return "Produit laitier"
        case .oil: return "Huile"
        case .beverage: return "Boisson"
        }
    }
    
    var icon: String {
        switch self {
        case .vegetable: return "🥕"
        case .fruit: return "🍎"
        case .fish: return "🐟"
        case .meat: return "🥩"
        case .starchy: return "🥔"
        case .dairy: return "🥛"
        case .oil: return "🫒"
        case .beverage: return "🥤"
        }
    }
}

enum TypeOfMeal: String, Codable, CaseIterable {
    case breakfast = "breakfast"
    case lunch = "lunch"
    case dinner = "dinner"
    case snack = "snack"
    
    var displayName: String {
        switch self {
        case .breakfast: return "Petit-déjeuner"
        case .lunch: return "Déjeuner"
        case .dinner: return "Dîner"
        case .snack: return "Collation"
        }
    }
    
    var icon: String {
        switch self {
        case .breakfast: return "sunrise.fill"
        case .lunch: return "sun.max.fill"
        case .dinner: return "moon.stars.fill"
        case .snack: return "cup.and.saucer.fill"
        }
    }
}
