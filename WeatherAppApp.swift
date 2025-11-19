//
//  WeatherAppApp.swift
//  WeatherApp
//
//  Created by Ayush Yadav on 19/11/25.
//

import SwiftUI

@main
struct WeatherAppApp: App {
    @StateObject private var locationManager = LocationManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(locationManager)
        }
    }
}
