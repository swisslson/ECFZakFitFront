//
//  MealService.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 02/12/2025.
//

import Foundation

final class MealService {
    static let shared = MealService()
    private let api = APIService.shared
    
    private init() {}
    
    // MARK: - Get Today Meals
    func getTodayMeals(token: String) async throws -> [AllMealDTO] {
        try await api.get("/meals/today", token: token)
    }
    
    // MARK: - Create Meal
    func createMeal(_ dto: CreateMealDTO, token: String) async throws -> AllMealDTO {
        try await api.post("/meals", body: dto, token: token)
    }
}
