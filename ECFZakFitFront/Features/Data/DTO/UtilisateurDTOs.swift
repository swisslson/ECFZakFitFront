//
//  UserDTO.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 01/12/2025.
//
import Foundation

// MARK: - User DTOs

struct UserCreateDTO: Codable {
    let email: String
    var password: String
    let firstName: String
    let lastName: String
}

struct LoginRequest: Codable {
    let email: String
    let password: String
}

struct LoginResponse: Codable {
    let token: String
}

struct UtilisateurDTO: Codable, Identifiable {
    let id: UUID?
    let email: String
    let firstName: String
    let lastName: String
    
    var yearOfBirth: Int?
    var size: Int?
    var weight: Int?
    var gender: UserGender?
    var frequencyOfActivity: Int?
    var preferredFoodType: UserTypePreferredPowerSupply?
    var bmr: Double?
    var typeOfDailyActivity: UserTypeOfDailyActivity?
    var calorieDaily: Double?
    var proteinDaily: Double?
    var lipidDaily: Double?
    var carbohydrateDaily: Double?
    var objectivePersonal: UserPersonalObjective?
}

struct UpdateBasicUserDTO: Codable {
    var firstName: String?
    var lastName: String?
    var email: String?
    var password: String?
}

struct UpdatePersonalUserDTO: Codable {
    var yearOfBirth: Int?
    var size: Int?
    var weight: Int?
    var gender: UserGender?
    var frequencyOfActivity: Int?
}

struct UpdatePreferencesDTO: Codable {
    var preferredFoodType: UserTypePreferredPowerSupply?
}

struct UpdateBmrDTO: Codable {
    let typeOfDailyActivity: String?
    let calorieDaily: Double?
    let proteinDaily: Double?
    let lipidDaily: Double?
    let carbohydrateDaily: Double?
    let objectivePersonal: UserPersonalObjective?
    let bmr: Double?
}

// MARK: - Extensions pour affichage

extension UtilisateurDTO {
    var genderText: String {
        guard let gender = gender else { return "Non renseigné" }
        return gender.displayName
    }

    var preferredFoodText: String {
        guard let pref = preferredFoodType else { return "Non renseigné" }
        return pref.displayName
    }

    var objectiveText: String {
        guard let obj = objectivePersonal else { return "Non renseigné" }
        return obj.displayName
    }
    
    var activityText: String {
        guard let activity = typeOfDailyActivity else { return "Non renseigné" }
        return activity.displayName
    }
}
