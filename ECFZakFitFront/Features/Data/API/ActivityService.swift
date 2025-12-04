//
//  ActivityService.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 02/12/2025.
//

import Foundation

final class ActivityService {
    static let shared = ActivityService()
    private let api = APIService.shared
    
    private init() {}
    
    // MARK: - Get Today Activities
    /// Récupère les activités du jour de l'utilisateur connecté
    func getTodayActivities(token: String) async throws -> [AllActivityDTO] {
        try await api.get("/activities/today", token: token)
    }
    
    // MARK: - Create Activity
    /// Crée une nouvelle activité
    func createActivity(_ dto: CreateActivityDTO, token: String) async throws -> AllActivityDTO {
        try await api.post("/activities", body: dto, token: token)
    }
    
    // MARK: - Filter Activities
    /// Filtre les activités selon les paramètres fournis
    func filterActivities(
        type: String? = nil,
        date: String? = nil,
        start: String? = nil,
        end: String? = nil,
        period: String? = nil,
        sort: String? = nil, // "asc" ou "desc"
        token: String
    ) async throws -> [AllActivityDTO] {
        var queryParams: [String] = []
        
        if let type = type {
            queryParams.append("type=\(type)")
        }
        if let date = date {
            queryParams.append("date=\(date)")
        }
        if let start = start {
            queryParams.append("start=\(start)")
        }
        if let end = end {
            queryParams.append("end=\(end)")
        }
        if let period = period {
            queryParams.append("period=\(period)")
        }
        if let sort = sort {
            queryParams.append("sort=\(sort)")
        }
        
        let queryString = queryParams.isEmpty ? "" : "?" + queryParams.joined(separator: "&")
        let endpoint = "/activities/filter\(queryString)"
        
        return try await api.get(endpoint, token: token)
    }
    
    // MARK: - Get All Types of Activity
    /// Récupère tous les types d'activités disponibles
    func getAllTypesOfActivity(token: String) async throws -> [TypeOfActivityDTO] {
        try await api.get("/types-activity", token: token)
    }
}
