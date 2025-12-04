//
//  HistoryService.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 03/12/2025.
//

import Foundation

final class HistoryService {
    static let shared = HistoryService()
    private let api = APIService.shared
    
    private init() {}
    
    // MARK: - Get History
    /// Récupère l'historique filtré des activités et repas
    func getHistory(
        period: String? = nil,
        start: String? = nil,
        end: String? = nil,
        type: String? = nil,
        token: String
    ) async throws -> HistoryResponse {
        var queryParams: [String] = []
        
        if let period = period {
            queryParams.append("period=\(period)")
        }
        if let start = start {
            queryParams.append("start=\(start)")
        }
        if let end = end {
            queryParams.append("end=\(end)")
        }
        if let type = type {
            queryParams.append("type=\(type)")
        }
        
        let queryString = queryParams.isEmpty ? "" : "?" + queryParams.joined(separator: "&")
        let endpoint = "/history\(queryString)"
        
        return try await api.get(endpoint, token: token)
    }
    
    // MARK: - Get Totals
    /// Récupère les totaux (calories, repas, etc.)
    func getTotals(
        period: String? = nil,
        start: String? = nil,
        end: String? = nil,
        type: String? = nil,
        token: String
    ) async throws -> TotalsResponse {
        var queryParams: [String] = []
        
        if let period = period {
            queryParams.append("period=\(period)")
        }
        if let start = start {
            queryParams.append("start=\(start)")
        }
        if let end = end {
            queryParams.append("end=\(end)")
        }
        if let type = type {
            queryParams.append("type=\(type)")
        }
        
        let queryString = queryParams.isEmpty ? "" : "?" + queryParams.joined(separator: "&")
        let endpoint = "/history/totals\(queryString)"
        
        return try await api.get(endpoint, token: token)
    }
    
    // MARK: - Get Stats
    /// Récupère les statistiques (activités/repas les plus fréquents)
    func getStats(token: String) async throws -> StatsResponse {
        try await api.get("/history/stats", token: token)
    }
}
