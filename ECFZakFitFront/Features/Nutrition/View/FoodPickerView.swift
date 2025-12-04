//
//  FoodPickerView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 02/12/2025.
//

import SwiftUI

struct FoodPickerView: View {
    @Environment(\.dismiss) var dismiss
    let foods: [AllFoodDTO]
    @Binding var selectedIngredients: [SelectedIngredient]
    
    @State private var searchText = ""
    @State private var selectedCategory: CategoryFood?
    @State private var quantity: [UUID: String] = [:] // UUID de food -> quantité en string
    
    var filteredFoods: [AllFoodDTO] {
        var result = foods
        
        // Filtre par catégorie
        if let category = selectedCategory {
            result = result.filter { $0.category == category }
        }
        
        // Filtre par recherche
        if !searchText.isEmpty {
            result = result.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
        
        return result
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Barre de recherche
                SearchBar(text: $searchText)
                    .padding()
                
                // Filtres par catégorie
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        CategoryFilterChip(
                            category: nil,
                            isSelected: selectedCategory == nil,
                            onTap: { selectedCategory = nil }
                        )
                        
                        ForEach(CategoryFood.allCases, id: \.self) { category in
                            CategoryFilterChip(
                                category: category,
                                isSelected: selectedCategory == category,
                                onTap: { selectedCategory = category }
                            )
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 8)
                
                // Liste des aliments
                if filteredFoods.isEmpty {
                    EmptyFoodListView()
                } else {
                    List {
                        ForEach(filteredFoods) { food in
                            FoodPickerRow(
                                food: food,
                                quantityText: Binding(
                                    get: { quantity[food.id!] ?? "" },
                                    set: { quantity[food.id!] = $0 }
                                ),
                                onAdd: {
                                    addFood(food)
                                },
                                isAlreadyAdded: selectedIngredients.contains(where: { $0.food.id == food.id })
                            )
                        }
                    }
                    .listStyle(.plain)
                }
            }
            
            .navigationTitle("Sélectionner un aliment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Annuler") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Valider") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
    
    // MARK: - Add Food
    private func addFood(_ food: AllFoodDTO) {
        guard let quantityStr = quantity[food.id!],
              let quantityInt = Int(quantityStr),
              quantityInt > 0 else {
            return
        }
        
        // Vérifier si l'aliment n'est pas déjà ajouté
        guard !selectedIngredients.contains(where: { $0.food.id == food.id }) else {
            return
        }
        
        selectedIngredients.append(SelectedIngredient(food: food, quantity: quantityInt))
        
        // Réinitialiser la quantité
        quantity[food.id!] = ""
    }
}

// MARK: - Search Bar
struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            
            TextField("Rechercher un aliment", text: $text)
                .textFieldStyle(.plain)
            
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(10)
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

// MARK: - Category Filter Chip
struct CategoryFilterChip: View {
    let category: CategoryFood?
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 6) {
                if let category = category {
                    Text(category.icon)
                        .font(.caption)
                    Text(category.displayName)
                        .font(.subheadline)
                } else {
                    Text("Tous")
                        .font(.subheadline)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(isSelected ? Color.green : Color(.systemGray6))
            .foregroundStyle(isSelected ? .white : .primary)
            .cornerRadius(20)
        }
    }
}

// MARK: - Food Picker Row
struct FoodPickerRow: View {
    let food: AllFoodDTO
    @Binding var quantityText: String
    let onAdd: () -> Void
    let isAlreadyAdded: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Nom et catégorie
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(food.name)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    HStack(spacing: 6) {
                        Text(food.category.icon)
                            .font(.caption2)
                        Text(food.category.displayName)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                
                Spacer()
                
                // Valeurs nutritionnelles de base
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(String(format: "%.0f", food.foodCalories)) kcal")
                        .font(.caption)
                        .fontWeight(.semibold)
                    
                    Text("pour \(food.calculationUnit) \(food.calculationUnit == 100 ? "g" : "unité")")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            
            // Valeurs détaillées
            HStack(spacing: 12) {
                NutrientBadge(label: "P", value: food.foodProteins, color: .red)
                NutrientBadge(label: "L", value: food.foodLipid, color: .purple)
                NutrientBadge(label: "G", value: food.carbohydrateFromFood, color: .yellow)
            }
            
            // Quantité et bouton d'ajout
            if !isAlreadyAdded {
                HStack(spacing: 12) {
                    TextField("Quantité", text: $quantityText)
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 100)
                    
                    Text(food.calculationUnit == 100 ? "grammes" : "unité(s)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Spacer()
                    
                    Button {
                        onAdd()
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.green)
                    }
                    .disabled(quantityText.isEmpty || Int(quantityText) ?? 0 <= 0)
                }
            } else {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                    Text("Déjà ajouté")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Nutrient Badge
struct NutrientBadge: View {
    let label: String
    let value: Double
    let color: Color
    
    var body: some View {
        HStack(spacing: 4) {
            Text(label)
                .font(.caption2)
                .fontWeight(.semibold)
                .foregroundStyle(color)
            Text(String(format: "%.1f", value))
                .font(.caption2)
            Text("g")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.1))
        .cornerRadius(8)
    }
}

// MARK: - Empty Food List View
struct EmptyFoodListView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "tray")
                .font(.system(size: 60))
                .foregroundStyle(.gray)
            
            Text("Aucun aliment trouvé")
                .font(.headline)
                .foregroundStyle(.secondary)
            
            Text("Essayez de modifier vos filtres")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
