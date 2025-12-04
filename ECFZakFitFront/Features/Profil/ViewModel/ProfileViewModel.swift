//
//  Untitled.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 01/12/2025.
//
import Foundation
import SwiftUI
import Observation

@Observable
class ProfileViewModel {
    var auth: AuthViewModel
    var isLoading = false
    var errorMessage: String?
    var successMessage: String?
    
    // États des modals
    var showEditBasicInfo = false
    var showEditPersonalInfo = false
    var showEditPreferences = false
    var showEditBMR = false
    
    init(auth: AuthViewModel) {
        self.auth = auth
    }
    
    // MARK: - Helper: Merge User Data
    /// Cette fonction fusionne les données utilisateur existantes avec les nouvelles
    /// pour éviter d'écraser les champs non retournés par le backend
    private func mergeUserData(existing: UtilisateurDTO?, updated: UtilisateurDTO) -> UtilisateurDTO {
        guard let existing = existing else { return updated }
        
        return UtilisateurDTO(
            id: updated.id ?? existing.id,
            email: updated.email,
            firstName: updated.firstName,
            lastName: updated.lastName,
            yearOfBirth: updated.yearOfBirth ?? existing.yearOfBirth,
            size: updated.size ?? existing.size,
            weight: updated.weight ?? existing.weight,
            gender: updated.gender ?? existing.gender,
            frequencyOfActivity: updated.frequencyOfActivity ?? existing.frequencyOfActivity,
            preferredFoodType: updated.preferredFoodType ?? existing.preferredFoodType,
            bmr: updated.bmr ?? existing.bmr,
            typeOfDailyActivity: updated.typeOfDailyActivity ?? existing.typeOfDailyActivity,
            calorieDaily: updated.calorieDaily ?? existing.calorieDaily,
            proteinDaily: updated.proteinDaily ?? existing.proteinDaily,
            lipidDaily: updated.lipidDaily ?? existing.lipidDaily,
            carbohydrateDaily: updated.carbohydrateDaily ?? existing.carbohydrateDaily,
            objectivePersonal: updated.objectivePersonal ?? existing.objectivePersonal
        )
    }
    
    // MARK: - Update Basic Info
    @MainActor
    func updateBasicInfo(firstName: String?, lastName: String?, email: String?, password: String?) async {
        guard let token = auth.token else { return }
        
        isLoading = true
        errorMessage = nil
        successMessage = nil
        
        let dto = UpdateBasicUserDTO(
            firstName: firstName,
            lastName: lastName,
            email: email,
            password: password
        )
        
        do {
            let updatedUser = try await UserService.shared.updateBasicProfile(dto, token: token)
            
            
            auth.currentUser = mergeUserData(existing: auth.currentUser, updated: updatedUser)
            
            successMessage = "Informations mises à jour avec succès"
            showEditBasicInfo = false
        } catch {
            errorMessage = parseError(error)
        }
        
        isLoading = false
    }
    
    // MARK: - Error Parsing
    private func parseError(_ error: Error) -> String {
        ErrorHandler.parse(error)
    }
    
    // MARK: - Update Personal Info
    @MainActor
    func updatePersonalInfo(
        yearOfBirth: Int?,
        size: Int?,
        weight: Int?,
        gender: UserGender?,
        frequencyOfActivity: Int?
    ) async {
        guard let token = auth.token else { return }
        
        isLoading = true
        errorMessage = nil
        successMessage = nil
        
        let dto = UpdatePersonalUserDTO(
            yearOfBirth: yearOfBirth,
            size: size,
            weight: weight,
            gender: gender,
            frequencyOfActivity: frequencyOfActivity
        )
        
        do {
            let updatedUser = try await UserService.shared.updatePersonalProfile(dto, token: token)
            
           
            auth.currentUser = mergeUserData(existing: auth.currentUser, updated: updatedUser)
            
            successMessage = "Informations personnelles mises à jour"
            showEditPersonalInfo = false
        } catch {
            errorMessage = parseError(error)
        }
        
        isLoading = false
    }
    
    // MARK: - Update Preferences
    @MainActor
    func updatePreferences(preferredFoodType: UserTypePreferredPowerSupply?) async {
        guard let token = auth.token else { return }
        
        isLoading = true
        errorMessage = nil
        successMessage = nil
        
        let dto = UpdatePreferencesDTO(preferredFoodType: preferredFoodType)
        
        do {
            let updatedUser = try await UserService.shared.updatePreferences(dto, token: token)
            
          
            auth.currentUser = mergeUserData(existing: auth.currentUser, updated: updatedUser)
            
            successMessage = "Préférences alimentaires mises à jour"
            showEditPreferences = false
        } catch {
            errorMessage = parseError(error)
        }
        
        isLoading = false
    }
    
    // MARK: - Update BMR
    @MainActor
    func updateBMR(
        typeOfDailyActivity: UserTypeOfDailyActivity?,
        calorieDaily: Double?,
        proteinDaily: Double?,
        lipidDaily: Double?,
        carbohydrateDaily: Double?,
        objectivePersonal: UserPersonalObjective?,
        bmr: Double?
    ) async {
        guard let token = auth.token else { return }
        
        isLoading = true
        errorMessage = nil
        successMessage = nil
        
        let dto = UpdateBmrDTO(
            typeOfDailyActivity: typeOfDailyActivity?.rawValue,
            calorieDaily: calorieDaily,
            proteinDaily: proteinDaily,
            lipidDaily: lipidDaily,
            carbohydrateDaily: carbohydrateDaily,
            objectivePersonal: objectivePersonal,
            bmr: bmr
        )
        
        do {
            let updatedUser = try await UserService.shared.updateBMR(dto, token: token)
            
           
            auth.currentUser = mergeUserData(existing: auth.currentUser, updated: updatedUser)
            
            successMessage = "Métabolisme mis à jour"
            showEditBMR = false
        } catch {
            errorMessage = parseError(error)
        }
        
        isLoading = false
    }
    
    // MARK: - Clear Messages
    func clearMessages() {
        errorMessage = nil
        successMessage = nil
    }
}
