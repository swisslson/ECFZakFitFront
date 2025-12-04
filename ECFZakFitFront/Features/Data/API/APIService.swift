//
//  APIService.swift
//  ECFZakFitFront
//
//  Created by cyrilH on 01/12/2025.
//

import Foundation

final class APIService {
    static let shared = APIService()
    let baseURL : String = "http://127.0.0.1:8080"
    
    private init() {}
    
    //METHODE GET
    func get<T: Decodable>(_ endpoint: String,token: String? = nil) async throws -> T {
        guard let url = URL(string : baseURL + endpoint) else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if let token = token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder.timestampDecoder.decode(T.self, from: data)
    }
    
    //METHODE POST
    func post<T: Codable, U: Decodable>(_ endpoint: String, body: T, token: String? = nil) async throws -> U {
        guard let url = URL(string : baseURL + endpoint) else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        //        Ajout du token d’authentification si disponible
        if let token = token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        request.httpBody = try JSONEncoder.timestampEncoder.encode(body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        switch httpResponse.statusCode {
        case 200..<300:
            return try JSONDecoder.timestampDecoder.decode(U.self, from: data)
        
        default:
            // Tente de décoder le message d'erreur Vapor
            if let err = try? JSONDecoder().decode(VaporErrorResponse.self, from: data) {
                throw NSError(
                    domain: "",
                    code: httpResponse.statusCode,
                    userInfo: [NSLocalizedDescriptionKey: err.reason]
                )
            }
            // Sinon message générique
            throw NSError(
                domain: "",
                code: httpResponse.statusCode,
                userInfo: [NSLocalizedDescriptionKey: "Erreur serveur (\(httpResponse.statusCode))"]
            )
        }
    }
    
    
    //METHODE DELETE
    func delete(_ endpoint: String) async throws {
        guard let url = URL(string : baseURL + endpoint) else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        
        let (_, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }
    }
    
    //METHODE PATCH
    func patch<T: Codable, U: Decodable>(_ endpoint: String, body: T, token: String? = nil) async throws -> U {
        guard let url = URL(string : baseURL + endpoint) else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "PATCH"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if let token = token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        request.httpBody = try JSONEncoder.timestampEncoder.encode(body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
                    throw URLError(.badServerResponse)
                }
        switch httpResponse.statusCode {
        case 200..<300:
            
            return try JSONDecoder.timestampDecoder.decode(U.self, from: data)
        default:
            // Tente de décoder le message d'erreur Vapor
            if let err = try? JSONDecoder().decode(VaporErrorResponse.self, from: data) {
                throw NSError(
                    domain: "",
                    code: httpResponse.statusCode,
                    userInfo: [NSLocalizedDescriptionKey: err.reason]
                )
            }
            // Sinon message générique
            throw NSError(
                domain: "",
                code: httpResponse.statusCode,
                userInfo: [NSLocalizedDescriptionKey: "Erreur serveur (\(httpResponse.statusCode))"]
            )
        }
        
    }
}

extension JSONDecoder {
    static var timestampDecoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .secondsSince1970
        return decoder
    }
}

extension JSONEncoder {
    static var timestampEncoder: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .secondsSince1970
        return encoder
    }
}
struct VaporErrorResponse: Codable {
    let reason: String
}
