//
//  ObjectiveService.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 01/12/2025.
//

import Foundation

final class ObjectiveService {
    static let shared = ObjectiveService()
    private let api = APIService.shared
    
    private init() {}
    
    // MARK: - Get Last Objectives By Type
    /// Récupère les 3 derniers objectifs (un par type)
    func getLastObjectivesByType(token: String) async throws -> [ObjectiveDisplayDTO] {
        try await api.get("/objectives/last-three", token: token)
    }
    
  
    
    // MARK: - Create Objectives
    /// Crée un ou plusieurs objectifs
    func createObjectives(_ dto: CreateObjectivesDTO, token: String) async throws -> [ObjectiveDisplayDTO] {
        try await api.post("/objectives", body: dto, token: token)
    }
 
}
