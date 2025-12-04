//
//  Date+Extensions.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 04/12/2025.
//

import Foundation

// MARK: - Date Extensions

extension Date {
    
    // MARK: - String Conversion
    
    /// Convertit une Date en string au format "yyyy-MM-dd"
    func toString(format: String = "yyyy-MM-dd") -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter.string(from: self)
    }
    
    /// Retourne un string formaté pour l'affichage (en français)
    /// Exemple: "Lundi 2 Décembre 2024"
    func toDisplayString() -> String {
        DateFormatter.frenchDate.string(from: self).capitalized
    }
    
    /// Formate la date en "HH:mm" (ex: "14:30")
    func toTimeString() -> String {
        DateFormatter.time.string(from: self)
    }
    
    /// Formate la date en "dd/MM/yyyy" (ex: "02/12/2024")
    func toShortDateString() -> String {
        DateFormatter.shortDate.string(from: self)
    }
    
    /// Formate la date en "dd/MM à HH:mm" (ex: "02/12 à 14:30")
    func toDateTimeString() -> String {
        DateFormatter.dateTime.string(from: self)
    }
    
    /// Formate la date en format relatif (ex: "Aujourd'hui à 14:30", "Hier à 10:15")
    func toRelativeDateTimeString() -> String {
        let calendar = Calendar.current
        
        if calendar.isDateInToday(self) {
            return "Aujourd'hui à \(self.toTimeString())"
        } else if calendar.isDateInYesterday(self) {
            return "Hier à \(self.toTimeString())"
        } else {
            return self.toDateTimeString()
        }
    }
    
    // MARK: - Date Calculations
    
    /// Retourne le début de la semaine (lundi)
    var startOfWeek: Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: self)
        return calendar.date(from: components) ?? self
    }
    
    /// Retourne la fin de la semaine (dimanche)
    var endOfWeek: Date {
        let calendar = Calendar.current
        let start = self.startOfWeek
        return calendar.date(byAdding: .day, value: 6, to: start) ?? self
    }
    
    /// Retourne le début du mois
    var startOfMonth: Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: self)
        return calendar.date(from: components) ?? self
    }
    
    /// Retourne la fin du mois
    var endOfMonth: Date {
        let calendar = Calendar.current
        let start = self.startOfMonth
        return calendar.date(byAdding: DateComponents(month: 1, second: -1), to: start) ?? self
    }
    
    /// Retourne le début du jour (00:00:00)
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }
    
    /// Retourne la fin du jour (23:59:59)
    var endOfDay: Date {
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: self)
        components.hour = 23
        components.minute = 59
        components.second = 59
        return calendar.date(from: components) ?? self
    }
}

// MARK: - String Extension pour Date Parsing

extension String {
    /// Convertit un string au format "yyyy-MM-dd" en Date
    func toDate() -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter.date(from: self)
    }
}
