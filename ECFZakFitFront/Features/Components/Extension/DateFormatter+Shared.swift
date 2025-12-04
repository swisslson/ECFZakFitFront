//
//  DateExtension.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 02/12/2025.
//

import Foundation

extension DateFormatter {
    
    /// Formatter pour affichage en français (ex: "Lundi 4 Décembre 2025")
    static let frenchDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "fr_FR")
        formatter.dateFormat = "EEEE d MMMM yyyy"
        return formatter
    }()
    
    /// Formatter pour l'API (ex: "2025-12-04")
    static let apiDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter
    }()
    
    /// Formatter pour affichage court (ex: "04/12/2025")
    static let shortDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "fr_FR")
        formatter.dateFormat = "dd/MM/yyyy"
        return formatter
    }()
    
    /// Formatter pour l'heure (ex: "14:30")
    static let time: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "fr_FR")
        formatter.dateFormat = "HH:mm"
        return formatter
    }()
    
    /// Formatter pour date et heure (ex: "04/12 à 14:30")
    static let dateTime: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "fr_FR")
        formatter.dateFormat = "dd/MM 'à' HH:mm"
        return formatter
    }()
}
