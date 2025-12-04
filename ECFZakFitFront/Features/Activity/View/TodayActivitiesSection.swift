//
//  TodayActivitiesSection.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 04/12/2025.
//

import SwiftUI


struct TodayActivitiesSection: View {
    @Bindable var viewModel: ActivityViewModel
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Activités du jour")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
            }
            
            if viewModel.isLoading {
                ProgressView()
                    .padding()
            } else if viewModel.todayActivities.isEmpty {
                EmptyActivityView(viewModel: viewModel)
            } else {
                ForEach(viewModel.todayActivities) { activity in
                    ActivityRowView(activity: activity)
                }
            }
        }
    }
}
