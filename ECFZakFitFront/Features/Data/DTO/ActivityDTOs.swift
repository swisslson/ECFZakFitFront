//
//  ActivityDTOs.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 02/12/2025.
//

import Foundation

// MARK: - Activity DTOs

struct CreateActivityDTO: Codable {
    let type: UUID
    let duration: Int
    let caloriesBurned: Int
    let name: String
}

struct UpdateActivityDTO: Codable {
    var typeOfActivityID: UUID?
    var duration: Int?
    var caloriesBurned: Int?
    var name: String?
}

struct AllActivityDTO: Codable, Identifiable {
    let id: UUID?
    let type: TypeOfActivityDTO
    let duration: Int?
    let caloriesBurned: Int?
    let name: String?
    let date: Date?
}

struct TypeOfActivityDTO: Codable, Identifiable, Hashable {
    let id: UUID?
    let name: NameOfActivity
}

// MARK: - Name of Activity Enum

enum NameOfActivity: String, Codable, CaseIterable {
    case cardio = "cardio"
    case bodybuilding = "bodybuilding"
    case yoga = "yoga"
 
    
    var displayName: String {
        switch self {
        case .cardio: return "cardio"
        case .bodybuilding: return "Musculation"
        case .yoga: return "Yoga"
        
        }
    }
    
    var icon: String {
        switch self {
        case .cardio: return "figure.run"
        case .bodybuilding: return "dumbbell.fill"
        case .yoga: return "figure.yoga"
        }
    }
}

// MARK: - Filter Options

enum ActivitySortOrder: String, CaseIterable {
    case ascending = "ascending"
    case descending = "descending"
    
    var displayName: String {
        switch self {
        case .ascending: return "Croissant"
        case .descending: return "Décroissant"
        }
    }
}

enum ActivityPeriod: String, CaseIterable {
    case week = "week"
    case month = "month"
    
    var displayName: String {
        switch self {
        case .week: return "Cette semaine"
        case .month: return "Ce mois"
        }
    }
}

extension TypeOfActivityDTO {
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID?.self, forKey: .id)

        let rawName = try container.decode(String.self, forKey: .name)
        name = NameOfActivity(rawValue: rawName) ?? .cardio // fallback propre
    }
}
