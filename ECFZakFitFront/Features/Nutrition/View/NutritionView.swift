//
//  NutritionView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 01/12/2025.
//

import SwiftUI

struct NutritionView: View {
    @State var auth: AuthViewModel
    @State private var viewModel: NutritionViewModel
    
    init(auth: AuthViewModel) {
        self._auth = State(initialValue: auth)
        self._viewModel = State(initialValue: NutritionViewModel(auth: auth))
    }
    
    var body: some View {
        MealHomeView(viewModel: viewModel)
    }
}

#Preview {
    NutritionView(auth: AuthViewModel())
}
