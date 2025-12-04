//
//  EditBMRView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 01/12/2025.
//

import SwiftUI

struct EditBMRView: View {
    @Bindable var viewModel: ProfileViewModel
    let user: UtilisateurDTO?
    
    @State private var bmr: String = ""
    @State private var typeOfDailyActivity: UserTypeOfDailyActivity?
    @State private var calorieDaily: String = ""
    @State private var proteinDaily: String = ""
    @State private var lipidDaily: String = ""
    @State private var carbohydrateDaily: String = ""
    @State private var useBMRCalculator: Bool = false
    @State private var objectivePersonal: UserPersonalObjective?
    @State private var useMacroCalculator: Bool = false
    
    
    @Environment(\.dismiss) var dismiss
    
    private var calculatedBMR: Double? {
        guard let user = user,
              let weight = user.weight,
              let size = user.size,
              let yearOfBirth = user.yearOfBirth,
              let gender = user.gender else {
            return nil
        }
        let age = Calendar.current.component(.year, from: Date()) - yearOfBirth
        
        // Formule de Harris-Benedict
        switch gender {
        case .man:
            return 88.362 + (13.397 * Double(weight)) + (4.799 * Double(size)) - (5.677 * Double(age))
        case .woman:
            return 447.593 + (9.247 * Double(weight)) + (3.098 * Double(size)) - (4.330 * Double(age))
        }
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Text("BMR (Métabolisme de base)")
                        Spacer()
                        TextField("Ex: 1500", text: $bmr)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }.onChange(of: bmr) { newValue, _ in
                        if useMacroCalculator {
                            autoCalculateMacros()
                        }
                    }
                } header: {
                    Text("Métabolisme")
                } footer: {
                    Text("Le BMR représente les calories que votre corps brûle au repos.")
                }
                Section {
                    Toggle("Utiliser le calculateur BMR automatique", isOn: $useBMRCalculator)
                        .onChange(of: useBMRCalculator) { newValue, _ in
                            if newValue {
                                autoCalculateBMR()
                                if useMacroCalculator {
                                    autoCalculateMacros()
                                }
                            }
                        }
                }
                
                Section("Activité quotidienne") {
                    Picker("Niveau d'activité", selection: $typeOfDailyActivity) {
                        Text("Non défini").tag(nil as UserTypeOfDailyActivity?)
                        ForEach(UserTypeOfDailyActivity.allCases, id: \.self) { activity in
                            Text(activity.displayName).tag(activity as UserTypeOfDailyActivity?)
                        }
                    }
                }
                
                Section("Objectif personnel") {
                    Picker("Objectif", selection: $objectivePersonal) {
                        Text("Non défini").tag(nil as UserPersonalObjective?)
                        ForEach(UserPersonalObjective.allCases, id: \.self) { objective in
                            Text(objective.displayName).tag(objective as UserPersonalObjective?)
                        }
                    }.onChange(of: objectivePersonal) { newValue, _ in
                        if useMacroCalculator {
                            autoCalculateMacros()
                        }
                    }
                }
                Section {
                    Toggle("Calcul automatique des apports", isOn: $useMacroCalculator)
                        .onChange(of: useMacroCalculator) { newValue, _ in
                            if newValue {
                                autoCalculateMacros()
                            }
                        }
                    
                }
                
                Section {
                    HStack {
                        Text("Calories")
                        Spacer()
                        TextField("Ex: 2000", text: $calorieDaily)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("Protéines (g)")
                        Spacer()
                        TextField("Ex: 150", text: $proteinDaily)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("Lipides (g)")
                        Spacer()
                        TextField("Ex: 65", text: $lipidDaily)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("Glucides (g)")
                        Spacer()
                        TextField("Ex: 250", text: $carbohydrateDaily)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                } header: {
                    Text("Apports quotidiens")
                } footer: {
                    Text("Définissez vos objectifs nutritionnels quotidiens.")
                }
                
                if let errorMessage = viewModel.errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Métabolisme & Apports")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") {
                        Task {
                            await saveChanges()
                        }
                    }
                    .disabled(viewModel.isLoading)
                }
            }
            .onAppear {
                loadUserData()
                if useBMRCalculator {
                    autoCalculateBMR()
                    if useMacroCalculator {
                        autoCalculateMacros()
                    }
                }
            }
            .onDisappear {
                viewModel.clearMessages()
            }
            .overlay {
                if viewModel.isLoading {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                    ProgressView()
                        .scaleEffect(1.5)
                }
            }
        }
    }
    
    private func loadUserData() {
        if let user = user {
            if let userBmr = user.bmr {
                bmr = String(format: "%.0f", userBmr)
            }
            typeOfDailyActivity = user.typeOfDailyActivity
            if let calories = user.calorieDaily {
                calorieDaily = String(format: "%.0f", calories)
            }
            if let protein = user.proteinDaily {
                proteinDaily = String(format: "%.0f", protein)
            }
            if let lipid = user.lipidDaily {
                lipidDaily = String(format: "%.0f", lipid)
            }
            if let carbs = user.carbohydrateDaily {
                carbohydrateDaily = String(format: "%.0f", carbs)
            }
            objectivePersonal = user.objectivePersonal
        }
    }
    
    private func saveChanges() async {
        viewModel.clearMessages()
        
        // Convertir les strings en Double
        let bmrDouble = Double(bmr)
        let calorieDouble = Double(calorieDaily)
        let proteinDouble = Double(proteinDaily)
        let lipidDouble = Double(lipidDaily)
        let carbsDouble = Double(carbohydrateDaily)
        
        // Vérifier si des changements ont été faits
        let hasChanges = bmrDouble != user?.bmr ||
        typeOfDailyActivity != user?.typeOfDailyActivity ||
        calorieDouble != user?.calorieDaily ||
        proteinDouble != user?.proteinDaily ||
        lipidDouble != user?.lipidDaily ||
        carbsDouble != user?.carbohydrateDaily || objectivePersonal != user?.objectivePersonal
        
        guard hasChanges else {
            dismiss()
            return
        }
        
        await viewModel.updateBMR(
            typeOfDailyActivity: typeOfDailyActivity,
            calorieDaily: calorieDouble,
            proteinDaily: proteinDouble,
            lipidDaily: lipidDouble,
            carbohydrateDaily: carbsDouble,
            objectivePersonal: objectivePersonal,
            bmr: bmrDouble
        )
        
        if viewModel.errorMessage == nil {
            dismiss()
        }
    }
    private func autoCalculateBMR() {
        guard let user = user,
              let weight = user.weight,
              let size = user.size,
              let yearOfBirth = user.yearOfBirth,
              let gender = user.gender else { return }
        
        let age = Calendar.current.component(.year, from: Date()) - yearOfBirth
        
        let calculated: Double
        switch gender {
        case .man:
            calculated = 88.362 + (13.397 * Double(weight)) + (4.799 * Double(size)) - (5.677 * Double(age))
        case .woman:
            calculated = 447.593 + (9.247 * Double(weight)) + (3.098 * Double(size)) - (4.330 * Double(age))
        }
        
        bmr = String(format: "%.0f", calculated)
    }
    private func autoCalculateMacros() {
        guard let bmrValue = Double(bmr),
              let objective = objectivePersonal else { return }
        
        // Exemple simple de calcul des macros selon l'objectif
        // Tu peux ajuster les ratios selon tes besoins
        var calories = bmrValue
        var proteinRatio = 0.3
        var lipidRatio = 0.25
        var carbRatio = 0.45
        
        switch objective {
        case .maintenance:
            calories = bmrValue
            proteinRatio = 0.3
            lipidRatio = 0.25
            carbRatio = 0.45
        case .masssocket:
            calories = bmrValue * 1.2
            proteinRatio = 0.25
            lipidRatio = 0.25
            carbRatio = 0.50
        case .dried:
            calories = bmrValue * 0.8
            proteinRatio = 0.35
            lipidRatio = 0.25
            carbRatio = 0.40
        }
        
        proteinDaily = String(format: "%.0f", calories * proteinRatio / 4) // 1g protein = 4 kcal
        lipidDaily = String(format: "%.0f", calories * lipidRatio / 9)     // 1g lipid = 9 kcal
        carbohydrateDaily = String(format: "%.0f", calories * carbRatio / 4) // 1g carb = 4 kcal
        calorieDaily = String(format: "%.0f", calories)
    }
}

#Preview {
    EditBMRView(
        viewModel: ProfileViewModel(auth: AuthViewModel()),
        user: nil
    )
}
