//
//  FoodService.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 02/12/2025.
//

import Foundation

final class FoodService {
    static let shared = FoodService()
    private let api = APIService.shared
    
    private init() {}
    
    // MARK: - Get All Foods for User
    func getAllFoodsForUser(token: String) async throws -> [AllFoodDTO] {
        try await api.get("/foods/me", token: token)
    }
    
    // MARK: - Create Food
    func createFood(_ dto: CreateFoodDTO, token: String) async throws -> AllFoodDTO {
        try await api.post("/foods", body: dto, token: token)
    }
}
