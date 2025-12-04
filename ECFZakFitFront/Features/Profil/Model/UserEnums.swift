//
//  UserEnums.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 01/12/2025.
//
import Foundation

// MARK: - User Enums (alignés avec le backend Vapor)

enum UserGender: String, Codable, CaseIterable {
    case man
    case woman
    
    var displayName: String {
        switch self {
        case .man: return "Homme"
        case .woman: return "Femme"
        }
    }
}

enum UserPersonalObjective: String, Codable, CaseIterable {
    case maintenance
    case masssocket  // Prise de masse
    case dried       // Sèche
    
    var displayName: String {
        switch self {
        case .maintenance: return "Maintien"
        case .masssocket: return "Prise de masse"
        case .dried: return "Sèche"
        }
    }
}

enum UserTypeOfDailyActivity: String, Codable, CaseIterable {
    case sedentary
    case twiceaweek
    case threeFourTimesAWeek
    case daily
    case intensive
    
    var displayName: String {
        switch self {
        case .sedentary: return "Sédentaire"
        case .twiceaweek: return "2x par semaine"
        case .threeFourTimesAWeek: return "3-4x par semaine"
        case .daily: return "Quotidien"
        case .intensive: return "Intensif"
        }
    }
}

enum UserTypePreferredPowerSupply: String, Codable, CaseIterable {
    
    case vegetarian = "vegetarian"
    case vegan = "vegan"
    case pescatarian = "pescatarian"
        case flexitarian = "flexitarian"
    
    var displayName: String {
        switch self {
        
        case .vegetarian: return "Végétarien"
        case .vegan: return "Végétalien"
        case .pescatarian: return "Pescétarien"
        case .flexitarian: return "Flexitarien"
        }
    }
}

