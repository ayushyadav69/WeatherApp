//
//  WeatherService.swift
//  WeatherApp
//
//  Created by Ayush Yadav on 19/11/25.
//

import Foundation

actor WeatherService {
    // Replace with your real API key if you have one
    private let apiKey = "ac1f83ddce7d4fbd8db75338242208"
    private let baseURL = "https://api.weatherapi.com/v1/current.json"
    
    enum WeatherError: Error, LocalizedError {
        case invalidURL
        case requestFailed(String)
        case decodingFailed
        
        var errorDescription: String? {
            switch self {
            case .invalidURL: return "Invalid URL."
            case .requestFailed(let msg): return msg
            case .decodingFailed: return "Failed to decode the weather data."
            }
        }
    }
    
    func fetchWeather(forCity city: String) async throws -> WeatherResponse {
        let encoded = city.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? city
        guard let url = URL(string: "\(baseURL)?key=\(apiKey)&q=\(encoded)&aqi=no") else {
            throw WeatherError.invalidURL
        }
        return try await fetch(url: url)
    }
    
    func fetchWeather(lat: Double, lon: Double) async throws -> WeatherResponse {
        guard let url = URL(string: "\(baseURL)?key=\(apiKey)&q=\(lat),\(lon)&aqi=no") else {
            throw WeatherError.invalidURL
        }
        return try await fetch(url: url)
    }
    
    private func fetch(url: URL) async throws -> WeatherResponse {
        var request = URLRequest(url: url)
        request.timeoutInterval = 15
        
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw WeatherError.requestFailed(error.localizedDescription)
        }
        
        guard let http = response as? HTTPURLResponse, 200...299 ~= http.statusCode else {
            let text = String(data: data, encoding: .utf8) ?? "HTTP \( (response as? HTTPURLResponse)?.statusCode ?? -1 )"
            throw WeatherError.requestFailed(text)
        }
        
        do {
            return try JSONDecoder().decode(WeatherResponse.self, from: data)
        } catch {
            throw WeatherError.decodingFailed
        }
    }
}
