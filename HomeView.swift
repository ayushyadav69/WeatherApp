//
//  HomeView.swift
//  WeatherApp
//
//  Created by Ayush Yadav on 19/11/25.
//

import SwiftUI
import MapKit

// HomeView.swift — simplified & split into smaller subviews to avoid compiler timeouts

struct HomeView: View {
    @EnvironmentObject var locationManager: LocationManager
    @StateObject private var vm = WeatherViewModel()

    // Task handle so we can cancel previous in-flight loads
    @State private var loadTask: Task<Void, Never>? = nil

    // small animation state for card appearance
    @State private var cardLoaded = false

    var body: some View {
        NavigationStack {
            ZStack {
                backgroundView()
                mainScroll()
            }
            .navigationTitle("Home")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Refresh") { scheduleLoad() }
                        .foregroundColor(.white)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: MapRequestView()) {
                        Image(systemName: "map").foregroundColor(.white)
                    }
                }
            }
            .task { scheduleLoad() }
            .onReceive(locationManager.$manualCity) { _ in scheduleLoad() }
            .onReceive(locationManager.$lastCoordinate) { _ in scheduleLoad() }
            .onReceive(NotificationCenter.default.publisher(for: .didChangeLocation)) { _ in scheduleLoad() }
            .onDisappear {
                loadTask?.cancel()
                loadTask = nil
            }
        }
    }

    // MARK: - Subviews (small, typed helpers)

    @ViewBuilder
    private func backgroundView() -> some View {
        LinearGradient(
            gradient: Gradient(colors: [.bgBlue, .bgPurple]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }

    @ViewBuilder
    private func mainScroll() -> some View {
        ScrollView {
            VStack(spacing: 20) {
                headerView()
                contentArea()
                Text(modeLabel())
                    .font(.footnote)
                    .foregroundColor(.white.opacity(0.8))
                    .padding(.top, 8)
                Spacer(minLength: 40)
            }
            .padding(.vertical)
        }
    }

    private func headerView() -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Current Weather")
                    .font(.title3)
                    .foregroundColor(.white.opacity(0.9))
            }
            Spacer()
            Image(systemName: "location.circle.fill")
                .font(.system(size: 28))
                .foregroundStyle(Color.white.opacity(0.95))
        }
        .padding(.horizontal)
    }

    @ViewBuilder
    private func contentArea() -> some View {
        if vm.isLoading && vm.weather == nil {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                .scaleEffect(1.2)
                .padding(.top, 30)
        } else if let error = vm.errorMessage, vm.weather == nil {
            errorCard(text: error)
                .padding(.horizontal)
        } else if let weather = vm.weather {
            weatherCardView(weather: weather)
                .padding(.horizontal)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .onAppear {
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                        cardLoaded = true
                    }
                }
        } else {
            Text("No weather data")
                .foregroundColor(.white.opacity(0.9))
                .padding(.top, 20)
        }
    }

    // MARK: - Small UI components

    private func errorCard(text: String) -> some View {
        VStack(spacing: 12) {
            Text("Could not load weather").font(.headline).foregroundColor(.black)
            Text(text).font(.caption).foregroundColor(.secondary)
            Button("Retry") { scheduleLoad() }
                .padding(.vertical, 8)
                .padding(.horizontal, 24)
                .background(Color.white)
                .cornerRadius(10)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(.regularMaterial)
        .cornerRadius(14)
        .shadow(radius: 8)
    }

    private func weatherCardView(weather: WeatherResponse) -> some View {
        // precompute strings
        let tempStr = String(format: "%.1f°C", weather.current.temp_c)
        let conditionStr = weather.current.condition.text
        let feelsStr = weather.current.feelslike_c.map { String(format: "%.1f°C", $0) }
        let windStr = weather.current.wind_kph.map { "\(Int($0)) kph" }
        let humStr = weather.current.humidity.map { "\($0)%" }
        let visStr = weather.current.vis_km.map { String(format: "%.1f km", $0) }

        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("\(weather.location.name), \(weather.location.region.isEmpty ? weather.location.country : weather.location.region)")
                        .font(.headline)
                        .foregroundColor(.white)
                    if let local = weather.location.localtime {
                        Text("Local: \(local)")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.85))
                    }
                }
                Spacer()
                AsyncImage(url: makeIconURL(path: weather.current.condition.icon)) { phase in
                    switch phase {
                    case .empty: ProgressView().tint(.white).frame(width: 64, height: 64)
                    case .success(let img): img.resizable().scaledToFit().frame(width: 80, height: 80).shadow(radius: 6)
                    case .failure: Image(systemName: "cloud.sun.fill").resizable().scaledToFit().frame(width: 64, height: 64).foregroundColor(.white)
                    @unknown default: EmptyView()
                    }
                }
            }

            HStack(alignment: .firstTextBaseline) {
                Text(tempStr)
                    .font(.system(size: 48, weight: .heavy))
                    .foregroundColor(.white)
                    .scaleEffect(cardLoaded ? 1 : 0.95)
                    .opacity(cardLoaded ? 1 : 0)

                VStack(alignment: .leading, spacing: 4) {
                    Text(conditionStr)
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.95))
                        .opacity(cardLoaded ? 1 : 0)
                    if let feels = feelsStr {
                        Text("Feels like \(feels)").font(.caption).foregroundColor(.white.opacity(0.85))
                    }
                }
                Spacer()
            }

            HStack(spacing: 10) {
                if let wind = windStr { InfoChip(icon: "wind", title: wind) }
                if let hum = humStr { InfoChip(icon: "humidity.fill", title: hum) }
                if let vis = visStr { InfoChip(icon: "eye.fill", title: vis) }
                Spacer()
            }

        }
        .padding()
        .background(
            LinearGradient(gradient: Gradient(colors: [.cardStart.opacity(0.95), .cardEnd.opacity(0.9)]),
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.2), radius: 12, x: 0, y: 6)
    }

    private func makeIconURL(path: String) -> URL? {
        var p = path
        if p.hasPrefix("//") { p = "https:" + p }
        else if p.hasPrefix("/") { p = "https://\(p.dropFirst())" }
        return URL(string: p)
    }

    private func modeLabel() -> String {
        if let city = locationManager.manualCity, !city.trimmingCharacters(in: .whitespaces).isEmpty {
            return "Showing weather for city: \(city)"
        } else if let coord = locationManager.lastCoordinate {
            let lat = String(format: "%.3f", coord.latitude)
            let lon = String(format: "%.3f", coord.longitude)
            return "Showing weather for coordinates: \(lat), \(lon)"
        } else {
            return "No location — enter a city or allow location."
        }
    }

    // MARK: - Loading / cancellation helpers

    private func scheduleLoad() {
        loadTask?.cancel()
        cardLoaded = false
        loadTask = Task { await loadAppropriateWeather() }
    }

    private func loadAppropriateWeather() async {
        vm.clear()
        if Task.isCancelled { return }

        if let city = locationManager.manualCity, !city.trimmingCharacters(in: .whitespaces).isEmpty {
            await vm.loadWeatherForCity(city)
        } else if let coord = locationManager.lastCoordinate {
            await vm.loadWeatherForCoordinates(lat: coord.latitude, lon: coord.longitude)
        } else {
            vm.errorMessage = "Location not available. Enter a city or allow location access."
        }
    }
}

// small reusable chip
private struct InfoChip: View {
    let icon: String
    let title: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon).font(.subheadline).foregroundColor(.white.opacity(0.9))
            Text(title).font(.caption2).foregroundColor(.white.opacity(0.95))
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 10)
        .background(Color.white.opacity(0.12))
        .cornerRadius(10)
    }
}

// MARK: - Previews
struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
            .environmentObject(LocationManager())
    }
}

