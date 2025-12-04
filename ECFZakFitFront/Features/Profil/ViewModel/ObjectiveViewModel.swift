//
//  ObjectiveViewModel.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 01/12/2025.
//

import Foundation
import SwiftUI
import Observation

@Observable
class ObjectiveViewModel {
    var auth: AuthViewModel
    var isLoading = false
    var errorMessage: String?
    var successMessage: String?
    
    // Objectifs actuels (derniers par type)
    var currentObjectives: [ObjectiveDisplayDTO] = []
    
    // États des modals
    var showEditObjectives = false
    
    init(auth: AuthViewModel) {
        self.auth = auth
    }
    
    // MARK: - Helper: Merge User Data (même logique que ProfileViewModel)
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
    
    // MARK: - Load Current Objectives
    @MainActor
    func loadCurrentObjectives() async {
        guard let token = auth.token else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let objectives = try await ObjectiveService.shared.getLastObjectivesByType(token: token)
            currentObjectives = objectives
        } catch {
            errorMessage = parseError(error)
        }
        
        isLoading = false
    }
    
    // MARK: - Create Objectives (toujours créer, jamais update)
    @MainActor
    func createObjectives(weight: Int?, activity: Int?, caloric: Int?) async {
        guard let token = auth.token else { return }
        
        isLoading = true
        errorMessage = nil
        successMessage = nil
        
        let dto = CreateObjectivesDTO(
            weight: weight,
            activity: activity,
            caloric: caloric
        )
        
        do {
            _ = try await ObjectiveService.shared.createObjectives(dto, token: token)
            
            // Recharger les objectifs pour avoir les derniers
            await loadCurrentObjectives()
            
            successMessage = "Objectifs enregistrés avec succès"
            showEditObjectives = false
        } catch {
            errorMessage = parseError(error)
        }
        
        isLoading = false
    }
    
    @MainActor
    func createObjectivesAndUpdateFrequency(
        weight: Int?,
        activity: Int?,
        caloric: Int?,
        frequencyOfActivity: Int?
    ) async {
        guard let token = auth.token else { return }
        
        isLoading = true
        errorMessage = nil
        successMessage = nil
        
        do {
            // Créer les objectifs si au moins un est fourni
            if weight != nil || activity != nil || caloric != nil {
                let objectivesDTO = CreateObjectivesDTO(
                    weight: weight,
                    activity: activity,
                    caloric: caloric
                )
                _ = try await ObjectiveService.shared.createObjectives(objectivesDTO, token: token)
            }
            
            // Mettre à jour la fréquence si fournie
            if let frequency = frequencyOfActivity {
                let personalDTO = UpdatePersonalUserDTO(
                    yearOfBirth: nil,
                    size: nil,
                    weight: nil,
                    gender: nil,
                    frequencyOfActivity: frequency
                )
                let updatedUser = try await UserService.shared.updatePersonalProfile(personalDTO, token: token)
                
                
                auth.currentUser = mergeUserData(existing: auth.currentUser, updated: updatedUser)
            }
            
            // Recharger les objectifs
            await loadCurrentObjectives()
            
            successMessage = "Objectifs enregistrés avec succès"
            showEditObjectives = false
        } catch {
            errorMessage = parseError(error)
        }
        
        isLoading = false
    }
    
    // MARK: - Error Parsing
    private func parseError(_ error: Error) -> String {
        ErrorHandler.parse(error)
    }
    
    // MARK: - Get Objective Value by Type
    func getObjectiveValue(for type: TypeOfObjective) -> Int? {
        currentObjectives.first(where: { $0.type == type })?.value
    }
    
    // MARK: - Get Objective Date by Type
    func getObjectiveDate(for type: TypeOfObjective) -> String? {
        currentObjectives.first(where: { $0.type == type })?.date
    }
    
    // MARK: - Clear Messages
    func clearMessages() {
        errorMessage = nil
        successMessage = nil
    }
}
