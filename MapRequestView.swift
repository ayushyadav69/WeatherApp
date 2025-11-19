//
//  MapRequestView.swift
//  WeatherApp
//
//  Created by Ayush Yadav on 19/11/25.
//

import SwiftUI
import MapKit

struct MapRequestView: View {
    @EnvironmentObject var locationManager: LocationManager
    @Environment(\.dismiss) private var dismiss

    @State private var manualCityInput: String = ""
    @State private var showSettingsAlert = false
    @State private var mapRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 20.5937, longitude: 78.9629),
        span: MKCoordinateSpan(latitudeDelta: 40, longitudeDelta: 40)
    )

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            VStack(spacing: 16) {
                // Map preview with rounded corners and subtle shadow
                Map(coordinateRegion: $mapRegion, interactionModes: .all, showsUserLocation: true)
                    .frame(height: 260)
                    .cornerRadius(16)
                    .shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 6)
                    .padding(.horizontal)

                VStack(spacing: 12) {
                    Text(cardTitle)
                        .font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(cardMessage)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    HStack(spacing: 12) {
                        // Use my current location button
                        Button(action: useCurrentLocationAndDismiss) {
                            Label("Use my current location", systemImage: "location.fill")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.accentColor.opacity(0.12))
                                .cornerRadius(10)
                        }

                        // Close button
                        Button(action: { dismiss() }) {
                            Image(systemName: "xmark")
                                .padding(12)
                                .background(Color(.systemBackground))
                                .cornerRadius(10)
                                .shadow(radius: 2)
                        }
                    }

                    // Manual city input with nice style
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        TextField("Enter city (e.g., Mumbai)", text: $manualCityInput)
                            .textFieldStyle(.plain)
                            .autocapitalization(.words)
                    }
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color(.systemBackground)))
                    .shadow(color: Color.black.opacity(0.03), radius: 4, x: 0, y: 2)
                    .padding(.top, 6)

                    Button(action: continueWithCity) {
                        Text("Continue with City")
                            .bold()
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(manualCityInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.gray.opacity(0.2) : Color.accentColor)
                            .cornerRadius(12)
                            .foregroundColor(manualCityInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? .secondary : .white)
                    }
                    .disabled(manualCityInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(14)
                .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 6)
                .padding(.horizontal)

                Spacer()
            } // VStack
            .onAppear {
                if let coord = locationManager.lastCoordinate {
                    mapRegion.center = coord
                    mapRegion.span = MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
                }
                if case .notDetermined = locationManager.authorizationStatus {
                    locationManager.requestPermission()
                }
                if let existing = locationManager.manualCity {
                    manualCityInput = existing
                }
            }
        } // ZStack
        .navigationTitle("Location")
        .navigationBarBackButtonHidden(true)
    }

    // MARK: - Actions
    private func useCurrentLocationAndDismiss() {
        locationManager.manualCity = nil

        if locationManager.authorizationStatus == .notDetermined {
            locationManager.requestPermission()
            dismiss()
            NotificationCenter.default.post(name: .didChangeLocation, object: nil)
        } else if locationManager.authorizationStatus == .denied || locationManager.authorizationStatus == .restricted {
            showSettingsAlert = true
        } else {
            locationManager.startUpdating()
            dismiss()
            NotificationCenter.default.post(name: .didChangeLocation, object: nil)
        }
    }

    private func continueWithCity() {
        let trimmed = manualCityInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        locationManager.manualCity = trimmed
        locationManager.stopUpdating()
        dismiss()
        NotificationCenter.default.post(name: .didChangeLocation, object: nil)
    }

    // MARK: - UI helpers
    private var cardTitle: String {
        switch locationManager.authorizationStatus {
        case .notDetermined: return "Allow Location Access"
        case .authorizedAlways, .authorizedWhenInUse: return "Location Enabled"
        case .denied: return "Location Denied"
        case .restricted: return "Location Restricted"
        default: return "Location"
        }
    }

    private var cardMessage: String {
        switch locationManager.authorizationStatus {
        case .notDetermined:
            return "We need your permission to show your current location and local weather."
        case .authorizedAlways, .authorizedWhenInUse:
            return "Tap Use my current location to show weather for where you are."
        case .denied, .restricted:
            return "Location cannot be accessed. You can open Settings or enter your city manually below."
        default:
            return ""
        }
    }
}

// MARK: - Preview
struct MapRequestView_Previews: PreviewProvider {
    static var previews: some View {
        MapRequestView().environmentObject(LocationManager())
    }
}




#Preview {
    MapRequestView()
}
