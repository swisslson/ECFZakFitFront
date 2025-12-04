//
//  Untitled.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 03/12/2025.
//

import Foundation
import SwiftUI
import Observation

@Observable
class ProgressViewModel {
    var auth: AuthViewModel
    var isLoading = false
    var errorMessage: String?
    
    var selectedPeriod: ProgressPeriod = .week
    var selectedFilterType: ProgressFilterType = .both
    
    var customStartDate: Date = Date().startOfWeek
    var customEndDate: Date = Date().endOfWeek
    var useCustomDates: Bool = false
    
    var history: HistoryResponse?
    var totals: TotalsResponse?
    var stats: StatsResponse?
    var dailySummaries: [DailySummary] = []
    
    var showFilterSheet = false
    var selectedActivity: AllActivityDTO?
    var selectedMeal: AllMealDTO?
    
    init(auth: AuthViewModel) {
        self.auth = auth
    }
    
    // MARK: - Computed Properties
    
    var dateRangeText: String {
        if useCustomDates {
            return "\(customStartDate.toDisplayString()) - \(customEndDate.toDisplayString())"
        } else {
            switch selectedPeriod {
            case .week:
                let start = Date().startOfWeek
                let end = Date().endOfWeek
                return "\(start.toDisplayString()) - \(end.toDisplayString())"
            case .month:
                return DateFormatter.frenchDate.string(from: Date())
            }
        }
    }
    
    var periodText: String {
        useCustomDates ? "Période personnalisée" : selectedPeriod.displayName
    }
    
    // MARK: - Data Loading
    
    @MainActor
    func loadData() async {
        guard let token = auth.token else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let (period, start, end) = getDateParameters()
            let type = selectedFilterType == .both ? nil : selectedFilterType.rawValue
            
            async let historyTask = HistoryService.shared.getHistory(
                period: period,
                start: start,
                end: end,
                type: type,
                token: token
            )
            
            async let totalsTask = HistoryService.shared.getTotals(
                period: period,
                start: start,
                end: end,
                type: type,
                token: token
            )
            
            async let statsTask = HistoryService.shared.getStats(token: token)
            
            let (historyResult, totalsResult, statsResult) = try await (historyTask, totalsTask, statsTask)
            
            history = historyResult
            totals = totalsResult
            stats = statsResult
            
            generateDailySummaries()
            
        } catch {
            errorMessage = ErrorHandler.parse(error)
        }
        
        isLoading = false
    }
    
    // MARK: - Date Parameters
    
    private func getDateParameters() -> (period: String?, start: String?, end: String?) {
        if useCustomDates {
            return (
                period: nil,
                start: customStartDate.toString(),
                end: customEndDate.toString()
            )
        } else {
            return (
                period: selectedPeriod.rawValue,
                start: nil,
                end: nil
            )
        }
    }
    
    // MARK: - Daily Summaries Generation (CORRIGÉ)
    
    private func generateDailySummaries() {
        guard let history = history else {
            dailySummaries = []
            return
        }
        
        let calendar = Calendar.current
        let startDate = useCustomDates ? customStartDate : (selectedPeriod == .week ? Date().startOfWeek : Date().startOfMonth)
        let endDate = useCustomDates ? customEndDate : (selectedPeriod == .week ? Date().endOfWeek : Date().endOfMonth)
        
        var summaries: [DailySummary] = []
        var currentDate = calendar.startOfDay(for: startDate)
        let finalDate = calendar.startOfDay(for: endDate)
        
        while currentDate <= finalDate {
            let dayActivities = history.activities.filter { activity in
                guard let activityDate = activity.date else { return false }
                return calendar.isDate(activityDate, inSameDayAs: currentDate)
            }
            
            let dayMeals = history.meals.filter { meal in
                guard let mealDate = meal.date else { return false }
                return calendar.isDate(mealDate, inSameDayAs: currentDate)
            }
            
            summaries.append(DailySummary(
                date: currentDate,
                activities: dayActivities,
                meals: dayMeals
            ))
            
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }
        
        dailySummaries = summaries
    }
    
    // MARK: - Actions
    
    func togglePeriod() {
        selectedPeriod = selectedPeriod == .week ? .month : .week
        useCustomDates = false
        Task {
            await loadData()
        }
    }
    
    func applyFilter() {
        showFilterSheet = false
        Task {
            await loadData()
        }
    }
    
    func resetFilter() {
        selectedFilterType = .both
        selectedPeriod = .week
        useCustomDates = false
        customStartDate = Date().startOfWeek
        customEndDate = Date().endOfWeek
        Task {
            await loadData()
        }
    }
    
    func clearError() {
        errorMessage = nil
    }
}
