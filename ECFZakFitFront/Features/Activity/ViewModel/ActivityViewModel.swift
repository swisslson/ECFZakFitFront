//
//  ActivityViewModel.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 02/12/2025.
//

import Foundation
import SwiftUI
import Observation

@Observable
class ActivityViewModel {
    var auth: AuthViewModel
    var objectiveVM: ObjectiveViewModel
    
    var isLoading = false
    var errorMessage: String?
    var successMessage: String?
    
    var todayActivities: [AllActivityDTO] = []
    var filteredActivities: [AllActivityDTO] = []
    var availableTypes: [TypeOfActivityDTO] = []
    
    var showCreateActivity = false
    var showFilters = false
    
    var selectedType: NameOfActivity?
    var selectedPeriod: ActivityPeriod?
    var selectedSortOrder: ActivitySortOrder = .descending
    var minDuration: Int?
    
    init(auth: AuthViewModel, objectiveVM: ObjectiveViewModel) {
        self.auth = auth
        self.objectiveVM = objectiveVM
    }
    
    // MARK: - Computed Properties
    
    var totalCaloriesToday: Int {
        todayActivities.reduce(0) { $0 + ($1.caloriesBurned ?? 0) }
    }
    
    var totalMinutesToday: Int {
        todayActivities.reduce(0) { $0 + ($1.duration ?? 0) }
    }
    
    var activityCount: Int {
        todayActivities.count
    }
    
    var caloriesProgress: Double {
        guard let objective = objectiveVM.getObjectiveValue(for: .caloric), objective > 0 else {
            return 0
        }
        return min(Double(totalCaloriesToday) / Double(objective), 1.0)
    }
    
    var activityProgress: Double {
        guard let objective = objectiveVM.getObjectiveValue(for: .activity), objective > 0 else {
            return 0
        }
        return min(Double(totalMinutesToday) / Double(objective), 1.0)
    }
    
    var activityFrequency: [NameOfActivity: Int] {
        var frequency: [NameOfActivity: Int] = [:]
        for activity in todayActivities {
            frequency[activity.type.name, default: 0] += 1
        }
        return frequency
    }
    
    // MARK: - Data Loading
    
    @MainActor
    func loadTodayActivities() async {
        guard let token = auth.token else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            todayActivities = try await ActivityService.shared.getTodayActivities(token: token)
        } catch {
            errorMessage = parseError(error)
        }
        
        isLoading = false
    }
    
    @MainActor
    func loadAvailableTypes() async {
        guard let token = auth.token else { return }
        
        do {
            availableTypes = try await ActivityService.shared.getAllTypesOfActivity(token: token)
        } catch {
            availableTypes = NameOfActivity.allCases.map { TypeOfActivityDTO(id: UUID(), name: $0) }
        }
    }
    
    // MARK: - Activity Management
    
    @MainActor
    func createActivity(typeID: UUID, duration: Int, caloriesBurned: Int, name: String) async {
        guard let token = auth.token else { return }
        
        isLoading = true
        errorMessage = nil
        successMessage = nil
        
        let dto = CreateActivityDTO(
            type: typeID,
            duration: duration,
            caloriesBurned: caloriesBurned,
            name: name
        )
        
        do {
            _ = try await ActivityService.shared.createActivity(dto, token: token)
            await loadTodayActivities()
            
            successMessage = "Activité créée avec succès"
            showCreateActivity = false
        } catch {
            errorMessage = parseError(error)
        }
        
        isLoading = false
    }
    
    // MARK: - Filtering
    
    @MainActor
    func filterActivities() async {
        guard let token = auth.token else { return }
        
        isLoading = true
        errorMessage = nil
        
        let typeParam = selectedType?.rawValue
        let periodParam = selectedPeriod?.rawValue.lowercased()
        let sortParam = selectedSortOrder == .ascending ? "asc" : "desc"
        
        do {
            var activities = try await ActivityService.shared.filterActivities(
                type: typeParam,
                period: periodParam,
                sort: sortParam,
                token: token
            )
            
            if let min = minDuration, min > 0 {
                activities = activities.filter { ($0.duration ?? 0) >= min }
            }
            
            filteredActivities = activities
        } catch {
            errorMessage = parseError(error)
        }
        
        isLoading = false
    }
    
    func resetFilters() {
        selectedType = nil
        selectedPeriod = nil
        selectedSortOrder = .descending
        minDuration = nil
        filteredActivities = []
    }
    
    // MARK: - Helpers
    
    func clearMessages() {
        errorMessage = nil
        successMessage = nil
    }
    
    func getCurrentDateFormatted() -> String {
        DateFormatter.frenchDate.string(from: Date()).capitalized
    }
    
    private func parseError(_ error: Error) -> String {
        ErrorHandler.parse(error)
    }
}
