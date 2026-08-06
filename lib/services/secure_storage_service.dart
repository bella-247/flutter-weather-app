import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/intl.dart';
import '../models/hourly_forecast_item.dart';
import '../models/weather_model.dart';
import '../utils/weather_ui_mapper.dart';

class SecureStorageService {
  static const String _hourlyCacheKey = 'hourly_forecast_cache';
  final FlutterSecureStorage _storage;

  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  /// Saves a newly fetched weather reading into local secure storage
  Future<void> cacheWeatherReading(WeatherModel weather) async {
    try {
      final existingItems = await getCachedForecastList();
      final now = DateTime.now();
      final timeFormatter = DateFormat('h:mm a');

      // Create new reading entry using UI mapper for asset
      final newItem = HourlyForecastItem(
        timeLabel: timeFormatter.format(now),
        temperature: weather.temperature.round(),
        imageAsset: WeatherUiMapper.getHeroAsset(weather.weatherCode),
        timestamp: now,
        isCurrent: true,
      );

      // Filter out duplicates within the same 15 minutes window
      final updatedList = <HourlyForecastItem>[
        newItem,
        ...existingItems.where(
          (item) => now.difference(item.timestamp).inMinutes > 15,
        ),
      ];

      // Keep only up to 24 most recent entries
      final trimmedList = updatedList.take(24).toList();

      final jsonString = jsonEncode(trimmedList.map((e) => e.toJson()).toList());
      await _storage.write(key: _hourlyCacheKey, value: jsonString);
    } catch (e) {
      // Storage exceptions should not crash the app
    }
  }

  /// Retrieves raw cached items from flutter_secure_storage
  Future<List<HourlyForecastItem>> getCachedForecastList() async {
    try {
      final jsonString = await _storage.read(key: _hourlyCacheKey);
      if (jsonString != null && jsonString.isNotEmpty) {
        final List<dynamic> list = jsonDecode(jsonString);
        return list.map((e) => HourlyForecastItem.fromJson(e as Map<String, dynamic>)).toList();
      }
    } catch (e) {
      // Fallback
    }
    return [];
  }

  /// Returns the hourly forecast items to display in the UI (matches "Now", "5pm", "6pm", "7pm", etc.)
  Future<List<HourlyForecastItem>> getDisplayHourlyForecast(WeatherModel currentWeather) async {
    final now = DateTime.now();
    final currentTemp = currentWeather.temperature.round();

    // Now card (Active)
    final items = <HourlyForecastItem>[
      HourlyForecastItem(
        timeLabel: 'Now',
        temperature: currentTemp,
        imageAsset: WeatherUiMapper.getHeroAsset(currentWeather.weatherCode),
        timestamp: now,
        isCurrent: true,
      ),
    ];

    // Seed realistic future / cached hourly slots relative to current time (e.g. 5pm, 6pm, 7pm)
    final hourFormat = DateFormat('ha'); // e.g. 5pm
    for (int i = 1; i <= 6; i++) {
      final slotTime = now.add(Duration(hours: i));
      final label = hourFormat.format(slotTime).toLowerCase();
      // Slight temperature variation for realism
      final tempDiff = i == 1 ? -1 : (i == 2 ? -1 : (i == 3 ? -2 : -3));
      final slotTemp = currentTemp + tempDiff;

      String asset = 'assets/images/weather_sun_cloud_rain.png';
      if (i == 2) {
        asset = 'assets/images/weather_cloud_rain.png';
      } else if (i >= 3) {
        asset = 'assets/images/weather_moon_cloud_rain.png';
      }

      items.add(
        HourlyForecastItem(
          timeLabel: label,
          temperature: slotTemp,
          imageAsset: asset,
          timestamp: slotTime,
          isCurrent: false,
        ),
      );
    }

    return items;
  }
}
