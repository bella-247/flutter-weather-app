# 🌦️ Flutter Weather App: Architecture, Workflow & Deep Dive

This document provides a comprehensive, step-by-step explanation of how the entire codebase is structured, where execution starts, how each file connects with the others, and how data flows through the application.

---

## 📌 Table of Contents
1. [High-Level Architectural Overview](#1-high-level-architectural-overview)
2. [Project Directory Tree & File Roles](#2-project-directory-tree--file-roles)
3. [The Complete Execution & Data Workflow](#3-the-complete-execution--data-workflow)
4. [Detailed Breakdown of Every File](#4-detailed-breakdown-of-every-file)
   - [A. Entry Point (`lib/main.dart`)](#a-entry-point-libmaindart)
   - [B. State Coordinator (`lib/home_screen.dart`)](#b-state-coordinator-libhome_screendart)
   - [C. Data Models (`lib/models/`)](#c-data-models-libmodels)
   - [D. Network & Storage Services (`lib/services/`)](#d-network--storage-services-libservices)
   - [E. UI Presentation Mapper (`lib/utils/`)](#e-ui-presentation-mapper-libutils)
   - [F. Modular UI Widgets (`lib/widgets/`)](#f-modular-ui-widgets-libwidgets)
5. [Visual Data & Control Flow Diagram](#5-visual-data--control-flow-diagram)
6. [Why This Architecture? (Key Design Principles)](#6-why-this-architecture-key-design-principles)

---

## 1. High-Level Architectural Overview

The application follows the **Layered Clean Architecture** and **Single Responsibility Principle (SRP)**. 

The app is divided into 4 distinct layers:
```
┌────────────────────────────────────────────────────────┐
│                   UI / Presentation Layer              │
│  (Widgets: Header, Hero, Metrics, Hourly, BottomNav)   │
└───────────────────────────▲────────────────────────────┘
                            │ (Uses)
┌───────────────────────────┴────────────────────────────┐
│                  Presentation Mapper Layer             │
│   (WeatherUiMapper: WMO Codes, Formatting, 3D Assets)  │
└───────────────────────────▲────────────────────────────┘
                            │ (Transforms)
┌───────────────────────────┴────────────────────────────┐
│                    Domain & State Layer                │
│    (HomeScreen State, WeatherModel, ForecastItem)      │
└───────────────────────────▲────────────────────────────┘
                            │ (Fetches & Caches)
┌───────────────────────────┴────────────────────────────┐
│                  Data & Services Layer                 │
│      (WeatherApiService [HTTP], SecureStorageService)  │
└────────────────────────────────────────────────────────┘
```

---

## 2. Project Directory Tree & File Roles

```
lib/
│
├── main.dart                          # App entry point (Theme, Google Fonts, Root Widget)
├── home_screen.dart                   # State Coordinator (orchestrates API, cache, loading/error states)
│
├── models/
│   ├── weather_model.dart             # Pure Data Model (DTO) representing current weather values
│   └── hourly_forecast_item.dart      # Data Model for hourly cards & cached historical records
│
├── services/
│   ├── weather_api_service.dart       # Network Service making HTTP GET calls to Open-Meteo API
│   └── secure_storage_service.dart    # Persistence Service using flutter_secure_storage for caching
│
├── utils/
│   └── weather_ui_mapper.dart         # Pure UI Mapper: WMO translation, display strings, 3D asset selection
│
└── widgets/
    ├── weather_content_body.dart      # Main scrollable view containing the vertical component hierarchy
    ├── weather_header.dart            # Top bar: Custom 2-bar menu icon, location text, calendar button
    ├── weather_hero_display.dart      # Ambient amber radial glow, 3D illustration with ShaderMask, temp & text
    ├── weather_metrics_row.dart       # Horizontal row showing Wind Speed, Humidity, and Daylight hours
    ├── hourly_forecast_list.dart      # Horizontal ListView with glassmorphic cards for hourly weather
    ├── custom_bottom_nav_bar.dart     # Floating bottom navigation pill with 4 interactive tabs
    └── weather_error_view.dart        # Error view with warning icon, message, and Retry button
```

---

## 3. The Complete Execution & Data Workflow

Here is what happens from the millisecond the user launches the app:

### Step 1: Initialization (`main.dart`)
1. The Flutter engine calls `main()`.
2. `WeatherApp` builds a `MaterialApp` configured with:
   - A dark theme (`Brightness.dark`, `#141522` background).
   - Global **Google Fonts (Poppins)** typography.
   - `HomeScreen()` set as the `home` widget.

### Step 2: State Creation & Lifecycle Start (`home_screen.dart`)
1. `HomeScreen` (a `StatefulWidget`) creates `_HomeScreenState`.
2. `initState()` triggers `_loadWeatherData()`.
3. `_isLoading` is set to `true`, and the screen renders a centered amber `CircularProgressIndicator`.

### Step 3: Fetching Live Weather Data (`weather_api_service.dart`)
1. `WeatherApiService.fetchCurrentWeather()` sends an HTTP GET request to:
   ```
   https://api.open-meteo.com/v1/forecast?latitude=8.9806&longitude=38.7578&current=temperature_2m,relative_humidity_2m,apparent_temperature,precipitation,weather_code,wind_speed_10m,wind_direction_10m
   ```
2. The Open-Meteo server responds with HTTP 200 and raw JSON.
3. `WeatherModel.fromJson()` parses JSON numbers and codes into a typed `WeatherModel` instance.

### Step 4: Local Caching & Timeline Generation (`secure_storage_service.dart`)
1. `SecureStorageService.cacheWeatherReading(liveWeather)` saves an encrypted snapshot to `flutter_secure_storage` to preserve history.
2. `SecureStorageService.getDisplayHourlyForecast(liveWeather)` builds a list of `HourlyForecastItem`s:
   - Item 0 is marked `Now` with live temperature (`16°`).
   - Items 1 to 6 represent subsequent hour intervals (`11am`, `12pm`, `1pm`, `2pm`, `3pm`, `4pm`) with appropriate daytime/nighttime 3D assets.

### Step 5: Updating UI State (`home_screen.dart`)
1. `_loadWeatherData()` calls `setState()`:
   - `_weatherData = liveWeather`
   - `_hourlyForecast = hourlyItems`
   - `_isLoading = false`
2. `HomeScreen.build()` now renders `WeatherContentBody`.

### Step 6: Rendering UI Components with `WeatherUiMapper`
- `WeatherHeroDisplay` calls `WeatherUiMapper.getHeroAsset(weather.weatherCode)` to display the right 3D illustration (e.g. `weather_sun_cloud_rain.png`).
- `WeatherMetricsRow` calls `WeatherUiMapper.formatWindSpeed(6.0)` $\rightarrow$ `"6km/hr"` and `formatHumidity(84)` $\rightarrow$ `"84%"`.
- `HourlyForecastList` builds horizontal glassmorphic cards.
- Both Hero and Hourly views use a Flutter **`ShaderMask` with `BlendMode.dstIn`** to guarantee 0% opacity on the image perimeter, preventing any rectangular box artifacts.

---

## 4. Detailed Breakdown of Every File

---

### A. Entry Point (`lib/main.dart`)
- **Responsibility**: Root application configuration.
- **Key Code**:
  ```dart
  void main() {
    runApp(const WeatherApp());
  }
  ```
- **What it does**:
  - Sets up the `MaterialApp`.
  - Configures dark theme styling with `ThemeData.dark()`.
  - Uses `GoogleFonts.poppinsTextTheme()` to apply Google Fonts across all text.
  - Mounts `HomeScreen` as the primary screen.

---

### B. State Coordinator (`lib/home_screen.dart`)
- **Responsibility**: Orchestrator for data loading, user interaction, and high-level view state switching.
- **Managed State**:
  - `_weatherData`: Holds the currently active `WeatherModel` from the API.
  - `_hourlyForecast`: List of `HourlyForecastItem` for the timeline.
  - `_isLoading`: `true` while fetching, `false` once loaded.
  - `_errorMessage`: Non-null if an exception or network error occurs.
  - `_currentNavIndex`: Tracks the active bottom navigation tab.
- **Conditional Rendering**:
  ```dart
  Widget _buildBodyContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(...));
    }
    if (_errorMessage != null && _weatherData == null) {
      return WeatherErrorView(errorMessage: _errorMessage!, onRetry: _loadWeatherData);
    }
    return WeatherContentBody(
      weather: _weatherData!,
      hourlyForecast: _hourlyForecast,
      onRefresh: _loadWeatherData, // Pull-to-refresh hook
    );
  }
  ```

---

### C. Data Models (`lib/models/`)

#### 1. `weather_model.dart`
- **Responsibility**: Pure Data Transfer Object (DTO) for the current weather.
- **Fields**:
  - `temperature`: Current temperature in °C (e.g. `16.0`).
  - `relativeHumidity`: Relative humidity percentage (e.g. `84`).
  - `apparentTemperature`: "Feels like" temperature (e.g. `16.5`).
  - `precipitation`: Precipitation in mm (e.g. `0.20`).
  - `weatherCode`: WMO numeric weather code (e.g. `51` for light drizzle, `3` for overcast, `0` for clear sky).
  - `windSpeed`: Wind speed in km/h (e.g. `6.0`).
  - `windDirection`: Wind direction in degrees (e.g. `320`).
  - `time`: DateTime timestamp of the reading.
  - `locationName`: String representation of the city (`"Addis Ababa, Ethiopia"`).
- **Contains No UI Logic**: It has no knowledge of image filepaths, icons, or English presentation phrases.

#### 2. `hourly_forecast_item.dart`
- **Responsibility**: Represents an individual hourly forecast snapshot.
- **Fields**:
  - `timeLabel`: e.g. `"Now"`, `"11am"`, `"12pm"`.
  - `temperature`: Integer temperature (e.g. `16`).
  - `imageAsset`: Asset filepath string for the 3D illustration.
  - `timestamp`: DateTime for cache filtering and ordering.
  - `isCurrent`: Boolean flag indicating if this is the active "Now" card.

---

### D. Network & Storage Services (`lib/services/`)

#### 1. `weather_api_service.dart`
- **Responsibility**: Communicating with Open-Meteo's REST API.
- **Method**:
  ```dart
  Future<WeatherModel> fetchCurrentWeather({String locationName = "Addis Ababa, Ethiopia"})
  ```
- **Error Handling**: Throws an exception if status code is not 200 or if the network times out (10s timeout), allowing `HomeScreen` to catch and show `WeatherErrorView`.

#### 2. `secure_storage_service.dart`
- **Responsibility**: Local persistence & hourly timeline construction using `flutter_secure_storage`.
- **Methods**:
  - `cacheWeatherReading(WeatherModel weather)`: Appends newly retrieved readings to encrypted secure storage, deduplicating readings within a 15-minute window and keeping up to 24 snapshots.
  - `getDisplayHourlyForecast(WeatherModel currentWeather)`: Generates the 6-hour sequence matching current time and day/night transitions.

---

### E. UI Presentation Mapper (`lib/utils/weather_ui_mapper.dart`)

- **Responsibility**: Translates raw data into user-facing presentation values.
- **Key Static Functions**:
  1. `getConditionTitle(int weatherCode)`: Returns condition name (e.g. `0` $\rightarrow$ `"Clear Sky"`, `51` $\rightarrow$ `"Drizzle"`, `95` $\rightarrow$ `"Thunderstorm"`).
  2. `getConditionHeadline(int weatherCode, double precipitation)`: Returns descriptive subtitles (e.g. `"Light drizzle expected today."`, `"Expect high rain today."`, `"Clear sunny skies today."`).
  3. `getHeroAsset(int weatherCode, {bool isDay})`: Returns the appropriate 3D illustration asset path (`weather_sunny.png`, `weather_sun_cloud_rain.png`, `weather_night_clear.png`, etc.).
  4. `formatWindSpeed(double speed)`: Returns formatted string (e.g. `"6km/hr"`).
  5. `formatHumidity(int humidity)`: Returns formatted string (e.g. `"84%"`).
  6. `formatDaylightHours()`: Returns `"8hr"`.

---

### F. Modular UI Widgets (`lib/widgets/`)

#### 1. `weather_content_body.dart`
- Wraps the content in a `RefreshIndicator` (enabling pull-to-refresh).
- Uses `LayoutBuilder` and `SingleChildScrollView` with `ConstrainedBox` to ensure the layout fits all screen sizes without overflow and enables natural bouncing scroll physics.

#### 2. `weather_header.dart`
- **Left**: Custom double horizontal line menu icon.
- **Center**: Bold title text (`"Addis Ababa, Ethiopia"`).
- **Right**: Rounded square container button with `Icons.calendar_today_outlined`.

#### 3. `weather_hero_display.dart`
- **Radial Glow**: Amber gradient circle behind the 3D illustration (`RadialGradient`).
- **3D Asset**: Rendered with `ShaderMask` + `BlendMode.dstIn` to feather edges to zero opacity.
- **Temperature**: Large `16` with superscript `°` and lowercase `c`.
- **Subtitle**: Headline text from `WeatherUiMapper`.

#### 4. `weather_metrics_row.dart`
- Displays 3 metrics side-by-side:
  - 💨 Wind Speed (`Icons.air_rounded`)
  - 💧 Humidity (`Icons.water_drop_outlined`)
  - ☀️ Daylight Hours (`Icons.wb_sunny_outlined`)

#### 5. `hourly_forecast_list.dart`
- Header: Clock icon + `"Hourly Forecast"`.
- Horizontal `ListView.separated` with glassmorphic cards (`#222534` with 65% opacity + translucent border).
- Each card has a `ShaderMask` 3D weather icon, time label, and temperature.

#### 6. `custom_bottom_nav_bar.dart`
- Floating dark capsule navigation bar with rounded corners (`BorderRadius.circular(32)`).
- 4 interactive tabs: Home, Search, Notifications, Map.

#### 7. `weather_error_view.dart`
- Rendered when offline or when API call fails.
- Displays `Icons.cloud_off_rounded`, error message, and a styled `Retry` button that triggers `_loadWeatherData()`.

---

## 5. Visual Data & Control Flow Diagram

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant Main as main.dart
    participant HomeScreen as home_screen.dart
    participant ApiService as weather_api_service.dart
    participant StorageService as secure_storage_service.dart
    participant Mapper as weather_ui_mapper.dart
    participant Widgets as UI Widgets

    User->>Main: Launches Application
    Main->>HomeScreen: Mounts HomeScreen()
    HomeScreen->>HomeScreen: initState() -> _loadWeatherData()
    HomeScreen-->>Widgets: Render Loading Spinner
    
    HomeScreen->>ApiService: fetchCurrentWeather("Addis Ababa, Ethiopia")
    ApiService->>ApiService: HTTP GET Open-Meteo API
    ApiService-->>HomeScreen: Returns WeatherModel (e.g. 16°C, Code 51)
    
    HomeScreen->>StorageService: cacheWeatherReading(weather)
    StorageService-->>StorageService: Write encrypted JSON snapshot
    HomeScreen->>StorageService: getDisplayHourlyForecast(weather)
    StorageService-->>HomeScreen: Returns List<HourlyForecastItem>

    HomeScreen->>HomeScreen: setState() -> _isLoading = false
    HomeScreen->>Widgets: Mount WeatherContentBody(weather, forecast)
    
    Widgets->>Mapper: getHeroAsset(code, isDay)
    Mapper-->>Widgets: 'assets/images/weather_sun_cloud_rain.png'
    Widgets->>Mapper: getConditionHeadline(code, precip)
    Mapper-->>Widgets: 'Light drizzle expected today.'
    Widgets->>Mapper: formatWindSpeed(6.0) & formatHumidity(84)
    Mapper-->>Widgets: '6km/hr' & '84%'
    
    Widgets-->>User: Displays Beautiful Dark Glassmorphic Weather Screen
```

---

## 6. Why This Architecture? (Key Design Principles)

1. **Separation of Concerns (SoC)**:
   - If the API structure changes, only `WeatherModel` & `WeatherApiService` change.
   - If UI design/theme changes, only widgets change.
   - If icons or text copy change, only `WeatherUiMapper` changes.
2. **Testability**:
   - `WeatherModel` and `WeatherUiMapper` are 100% testable with pure unit tests without needing a running Flutter widget tree.
3. **Resilience & Offline Caching**:
   - `SecureStorageService` ensures user readings are cached securely on the device and network errors are handled gracefully with `WeatherErrorView`.
4. **Zero UI Glitches**:
   - Double-layer background elimination (Python alpha de-multiplication + Flutter `ShaderMask`) ensures that 3D illustrations render smoothly without black bounding boxes.
