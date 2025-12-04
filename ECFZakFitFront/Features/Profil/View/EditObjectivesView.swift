//
//  EditObjectivesView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 01/12/2025.
//

import SwiftUI

struct EditObjectivesView: View {
    @Bindable var viewModel: ObjectiveViewModel
    
    @State private var weight: String = ""
    @State private var activity: String = ""
    @State private var caloric: String = ""
    @State private var frequencyOfActivity: String = ""
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Image(systemName: "figure.stand")
                            .foregroundColor(.blue)
                            .frame(width: 30)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Objectif de poids")
                                .font(.headline)
                            Text("Votre poids cible")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        
                        Spacer()
                        
                        TextField("Ex: 70", text: $weight)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        
                        Text("kg")
                            .foregroundColor(.gray)
                    }
                } header: {
                    Text("Poids")
                }
                Section {
                                    HStack {
                                        Image(systemName: "calendar")
                                            .foregroundColor(.purple)
                                            .frame(width: 30)
                                        
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("Fréquence d'activité")
                                                .font(.headline)
                                            Text("Nombre de séances par semaine")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                        }
                                        
                                        Spacer()
                                        
                                        TextField("Ex: 3", text: $frequencyOfActivity)
                                            .keyboardType(.numberPad)
                                            .multilineTextAlignment(.trailing)
                                            .frame(width: 80)
                                        
                                        Text("/ semaine")
                                            .foregroundColor(.gray)
                                            .font(.caption)
                                    }
                } header: {
                                    Text("Fréquence")
                                }
                
                Section {
                    HStack {
                        Image(systemName: "figure.run")
                            .foregroundColor(.green)
                            .frame(width: 30)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Objectif d'activité")
                                .font(.headline)
                            Text("Minutes d'activité par jour")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        
                        Spacer()
                        
                        TextField("Ex: 30", text: $activity)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        
                        Text("min/jour")
                            .foregroundColor(.gray)
                    }
                } header: {
                    Text("Activité quotidienne")
                }
                
                Section {
                    HStack {
                        Image(systemName: "flame.fill")
                            .foregroundColor(.orange)
                            .frame(width: 30)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Objectif calorique")
                                .font(.headline)
                            Text("Calories à consommer par jour")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        
                        Spacer()
                        
                        TextField("Ex: 2000", text: $caloric)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        
                        Text("kcal")
                            .foregroundColor(.gray)
                    }
                } header: {
                    Text("Calories")
                }
                
                Section {
                    Text("💡 Conseil")
                        .font(.headline)
                    Text("Définissez des objectifs réalistes et progressifs. Vous pouvez modifier vos objectifs à tout moment.")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                if let errorMessage = viewModel.errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Définir mes objectifs")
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
                            await saveObjectives()
                        }
                    }
                    .disabled(viewModel.isLoading || !hasAtLeastOneValue)
                }
            }
            .onAppear {
                loadCurrentValues()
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
    
    // MARK: - Computed Properties
    
    private var hasAtLeastOneValue: Bool {
        !weight.isEmpty || !activity.isEmpty || !caloric.isEmpty
    }
    
    // MARK: - Methods
    
    private func loadCurrentValues() {
        if let weightValue = viewModel.getObjectiveValue(for: .weight) {
            weight = String(weightValue)
        }
        if let activityValue = viewModel.getObjectiveValue(for: .activity) {
            activity = String(activityValue)
        }
        if let caloricValue = viewModel.getObjectiveValue(for: .caloric) {
            caloric = String(caloricValue)
        }
        if let freq = viewModel.auth.currentUser?.frequencyOfActivity {
                    frequencyOfActivity = String(freq)
                }
    }
    
    private func saveObjectives() async {
        viewModel.clearMessages()
        
        let weightInt = Int(weight)
        let activityInt = Int(activity)
        let caloricInt = Int(caloric)
        let frequencyInt = Int(frequencyOfActivity)
        
        // Vérifier si au moins une valeur est fournie
        guard weightInt != nil || activityInt != nil || caloricInt != nil || frequencyInt != nil else {
                viewModel.errorMessage = "Veuillez remplir au moins un objectif"
                return
            }
        
        // Toujours créer (même si on "modifie", on crée un nouvel objectif)
        await viewModel.createObjectivesAndUpdateFrequency(
                    weight: weightInt,
                    activity: activityInt,
                    caloric: caloricInt,
                    frequencyOfActivity: frequencyInt
                )
        if viewModel.errorMessage == nil {
            dismiss()
        }
    }
}

#Preview {
    EditObjectivesView(
        viewModel: ObjectiveViewModel(auth: AuthViewModel())
    )
}
