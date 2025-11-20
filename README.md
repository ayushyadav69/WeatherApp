# 📱 WeatherApp — SwiftUI + CoreLocation + WeatherAPI

A beautifully designed SwiftUI weather application that lets users fetch weather using **current location** or **manual city input**.  
The app features real-time weather, smooth animations, map integration, async networking, and a modern UI.

---

## ✨ Features

### 🗺️ Location-Based Weather
- App starts with a **Map screen** asking for location access.
- If permission is granted → fetches weather using your coordinates.
- If denied → user can manually enter their city.

### 🌤️ Manual City Selection
- Change city anytime using **Change Location** on the Home screen.
- Enter any city (e.g., Noida, Mumbai, London).
- Weather reloads instantly.
- Option to switch back to **Use My Current Location**.

### 🎨 Modern UI
- Beautiful gradient background  
- Smooth animations  
- Weather card with icons  
- Rounded map preview  
- Clean and responsive layout  

### ⚙️ Technology Used
- SwiftUI
- CoreLocation
- MapKit
- Async/Await URLSession
- WeatherAPI.com
- MVVM architecture
- Task cancellation for reliability

---

```
/Screenshots
 ├── Home.png
 ├── Map.png
 ├── Permissions.png
```

---

## 🧱 Project Structure

```
WeatherApp
│
├── Models
│   └── WeatherResponse.swift
│
├── ViewModels
│   ├── WeatherViewModel.swift
│   └── LocationManager.swift
│
├── Views
│   ├── ContentView.swift
│   ├── HomeView.swift
│   └── MapRequestView.swift
│
├── Networking
│   └── WeatherService.swift
│
├── Helpers
│   ├── Notifications.swift
│   └── Colors.swift
│
└── Assets.xcassets
```

---

## 🔧 Setup Instructions

### **1. Clone the Repository**
```bash
git clone https://github.com/yourusername/WeatherApp.git
cd WeatherApp
```

### **2. Open the Project in Xcode**
Open:
```
WeatherApp.xcodeproj
```

### **3. API Key (Already Added for Demo)**  
This project uses the default API key **already included in WeatherService.swift**:

```
ac1f83ddce7d4fbd8db75338242208
```

Used like:

```swift
http://api.weatherapi.com/v1/current.json?key=ac1f83ddce7d4fbd8db75338242208&q=PLACE&aqi=no
```

You may replace it with your own later if needed.

### **4. Add Required Permission in Info.plist**
Add:

```
Privacy - Location When In Use Usage Description
“This app needs your location to show weather information.”
```

### **5. Run the App**
Choose a simulator or device:

```
⌘ + R
```

---

## 🌐 Weather API Info

Endpoint used:
```
http://api.weatherapi.com/v1/current.json
```

Examples:
- City search → `q=Noida`
- Coordinates search → `q=28.5355,77.3910`

## 👨‍💻 Author
**Ayush Yadav**

If you found this project useful, please ⭐ the repository!
