//
//  WeatherModels.swift
//  WeatherApp
//
//  Created by Ayush Yadav on 19/11/25.
//

import Foundation

struct WeatherResponse: Codable {
    let location: WeatherLocation
    let current: WeatherCurrent
}

struct WeatherLocation: Codable {
    let name: String
    let region: String
    let country: String
    let lat: Double
    let lon: Double
    let localtime: String?
}

struct WeatherCurrent: Codable {
    let temp_c: Double
    let temp_f: Double
    let condition: WeatherCondition
    let wind_kph: Double?
    let humidity: Int?
    let feelslike_c: Double?
    let vis_km: Double?
}

struct WeatherCondition: Codable {
    let text: String
    let icon: String
}
