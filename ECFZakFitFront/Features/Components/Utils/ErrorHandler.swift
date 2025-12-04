//
//  Untitled.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 04/12/2025.
//

import Foundation

/// Gestionnaire centralisé des erreurs
struct ErrorHandler {
    
    /// Parse une erreur et retourne un message utilisateur friendly
    /// - Parameter error: L'erreur à parser
    /// - Returns: Message d'erreur lisible par l'utilisateur
    static func parse(_ error: Error) -> String {
        let errorString = error.localizedDescription
        let nsError = error as NSError
        let statusCode = nsError.code
        
        // Si l'erreur contient déjà un message personnalisé du backend, l'utiliser
        if !errorString.contains("Erreur serveur") &&
           !errorString.isEmpty &&
           statusCode >= 400 {
            return errorString
        }
        
        // Sinon, utiliser un message générique basé sur le code HTTP
        return messageForStatusCode(statusCode, errorString: errorString)
    }
    
    private static func messageForStatusCode(_ code: Int, errorString: String) -> String {
        switch code {
        case 400:
            return "Les valeurs fournies sont invalides"
        case 401:
            return "Votre session a expiré. Veuillez vous reconnecter"
        case 403:
            return "Vous n'avez pas les permissions nécessaires"
        case 404:
            return "Ressource introuvable"
        case 409:
            return "Ces données sont déjà enregistrées"
        case 422:
            return "Les données envoyées ne sont pas valides"
        case 500...599:
            return "Erreur serveur. Veuillez réessayer"
        default:
            if errorString.contains("network") || errorString.contains("internet") {
                return "Erreur de connexion. Vérifiez votre connexion internet"
            }
            return "Une erreur est survenue. Veuillez réessayer"
        }
    }
}
