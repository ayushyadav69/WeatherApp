//
//  ContentView.swift
//  WeatherApp
//
//  Created by Ayush Yadav on 19/11/25.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var locationManager: LocationManager
    @State private var showHome = false
    
    var body: some View {
        Group {
            if showHome {
                NavigationStack {
                    HomeView()
                }
            } else {
                // Start with MapRequestView (asks permission / allow manual city)
                MapRequestView()
            }
        }
        .onReceive(locationManager.$authorizationStatus) { status in
            switch status {
            case .authorizedAlways, .authorizedWhenInUse:
                // small delay to let location updates arrive
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    locationManager.startUpdating()
                    showHome = true
                }
            default:
                // if permission gets revoked, stay on Map screen
                break
            }
        }
        .onReceive(locationManager.$manualCity) { city in
            if let c = city, !c.trimmingCharacters(in: .whitespaces).isEmpty {
                // user entered a city — go to Home
                showHome = true
            }
        }
    }
}

#Preview {
    ContentView()
}
