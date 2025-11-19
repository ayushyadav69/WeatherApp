//
//  WeatherViewModel.swift
//  WeatherApp
//
//  Created by Ayush Yadav on 19/11/25.
//

import Foundation

@MainActor
final class WeatherViewModel: ObservableObject {
    @Published var weather: WeatherResponse?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let service = WeatherService()
    
    func loadWeatherForCity(_ city: String) async {
        isLoading = true
        errorMessage = nil
        weather = nil
        do {
            let resp = try await service.fetchWeather(forCity: city)
            weather = resp
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
        isLoading = false
    }
    
    func loadWeatherForCoordinates(lat: Double, lon: Double) async {
        isLoading = true
        errorMessage = nil
        weather = nil
        do {
            let resp = try await service.fetchWeather(lat: lat, lon: lon)
            weather = resp
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
        isLoading = false
    }
    
    func clear() {
        weather = nil
        errorMessage = nil
        isLoading = false
    }
}
