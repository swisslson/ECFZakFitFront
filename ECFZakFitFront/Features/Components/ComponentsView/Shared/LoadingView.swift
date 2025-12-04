//
//  LoadingView.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 04/12/2025.
//

import SwiftUI

/// Vue de chargement réutilisable
struct LoadingView: View {
    var message: String? = nil
    var tintColor: Color = .blue
    
    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
                .tint(tintColor)
            
            if let message = message {
                Text(message)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(UIColor.systemBackground).opacity(0.9))
    }
}

/// Vue de chargement en overlay
struct LoadingOverlay: ViewModifier {
    let isLoading: Bool
    var message: String? = nil
    
    func body(content: Content) -> some View {
        content
            .overlay {
                if isLoading {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                    
                    LoadingView(message: message)
                }
            }
    }
}

extension View {
    /// Ajoute un overlay de chargement
    func loading(_ isLoading: Bool, message: String? = nil) -> some View {
        modifier(LoadingOverlay(isLoading: isLoading, message: message))
    }
}

#Preview("Simple") {
    LoadingView()
}

#Preview("With Message") {
    LoadingView(message: "Chargement en cours...")
}

#Preview("In View") {
    ScrollView {
        VStack(spacing: 20) {
            ForEach(0..<5) { _ in
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray.opacity(0.2))
                    .frame(height: 100)
            }
        }
        .padding()
    }
    .loading(true, message: "Chargement des données...")
}
