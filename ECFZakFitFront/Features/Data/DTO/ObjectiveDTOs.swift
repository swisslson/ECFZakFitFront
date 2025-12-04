//
//  Untitled.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 01/12/2025.
//

import Foundation

// MARK: - Objective DTOs

struct CreateObjectivesDTO: Codable {
    var weight: Int?
    var activity: Int?
    var caloric: Int?
}

struct ObjectiveDisplayDTO: Codable, Identifiable {
    var id: UUID?
    var type: TypeOfObjective
    var value: Int
    var date: String? // Date déjà formatée en string par le backend
}

// MARK: - Type of Objective Enum

enum TypeOfObjective: String, Codable, CaseIterable {
    case weight
    case activity
    case caloric
    
    var displayName: String {
        switch self {
        case .weight: return "Poids"
        case .activity: return "Activité"
        case .caloric: return "Calories"
        }
    }
    
    var unit: String {
        switch self {
        case .weight: return "kg"
        case .activity: return "min"
        case .caloric: return "kcal"
        }
    }
    
    var icon: String {
        switch self {
        case .weight: return "figure.stand"
        case .activity: return "figure.run"
        case .caloric: return "flame.fill"
        }
    }
    
    var color: String {
        switch self {
        case .weight: return "blue"
        case .activity: return "green"
        case .caloric: return "orange"
        }
    }
}
