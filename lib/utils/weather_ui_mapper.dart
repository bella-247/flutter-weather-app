class WeatherUiMapper {
  /// Maps WMO weather code to a human-readable condition title
  static String getConditionTitle(int weatherCode) {
    switch (weatherCode) {
      case 0:
        return 'Clear Sky';
      case 1:
      case 2:
        return 'Partly Cloudy';
      case 3:
        return 'Overcast';
      case 45:
      case 48:
        return 'Foggy';
      case 51:
      case 53:
      case 55:
        return 'Drizzle';
      case 61:
      case 63:
      case 65:
      case 80:
      case 81:
      case 82:
        return 'Rainy';
      case 71:
      case 73:
      case 75:
      case 85:
      case 86:
        return 'Snow';
      case 95:
      case 96:
      case 99:
        return 'Thunderstorm';
      default:
        return 'Partly Cloudy';
    }
  }

  /// Maps weather code and precipitation to user-facing headline
  static String getConditionHeadline(int weatherCode, double precipitation) {
    if (weatherCode == 0) {
      return 'Clear sunny skies today.';
    } else if (weatherCode == 1 || weatherCode == 2) {
      return 'Partly cloudy throughout the day.';
    } else if (weatherCode == 3) {
      return 'Overcast clouds today.';
    } else if (weatherCode >= 51 && weatherCode <= 55) {
      return 'Light drizzle expected today.';
    } else if (weatherCode >= 60 && weatherCode <= 69 || weatherCode >= 80 && weatherCode <= 82) {
      if (precipitation > 1.0 || weatherCode >= 63) {
        return 'Expect high rain today.';
      }
      return 'Expect light rain today.';
    } else if (weatherCode >= 71 && weatherCode <= 86) {
      return 'Snowfall expected today.';
    } else if (weatherCode >= 95) {
      return 'Expect thunderstorms today.';
    }
    return 'Expect moderate weather today.';
  }

  /// Resolves the corresponding 3D asset image path based on weather code and day/night
  static String getHeroAsset(int weatherCode, {bool isDay = true}) {
    switch (weatherCode) {
      case 0:
        return isDay
            ? 'assets/images/weather_sunny.png'
            : 'assets/images/weather_night_clear.png';
      case 1:
      case 2:
      case 45:
      case 48:
        return 'assets/images/weather_partly_cloudy.png';
      case 3:
        return 'assets/images/weather_overcast.png';
      case 51:
      case 53:
      case 55:
      case 61:
        return 'assets/images/weather_sun_cloud_rain.png';
      case 63:
      case 65:
      case 80:
      case 81:
      case 82:
        return isDay
            ? 'assets/images/weather_cloud_rain.png'
            : 'assets/images/weather_moon_cloud_rain.png';
      case 71:
      case 73:
      case 75:
      case 77:
      case 85:
      case 86:
        return 'assets/images/weather_snow.png';
      case 95:
      case 96:
      case 99:
        return 'assets/images/weather_thunderstorm.png';
      default:
        return 'assets/images/weather_partly_cloudy.png';
    }
  }

  /// Formats wind speed to display string (e.g. "11km/hr")
  static String formatWindSpeed(double speed) => '${speed.round()}km/hr';

  /// Formats humidity with leading zero padding (e.g. "02%" or "84%")
  static String formatHumidity(int humidity) => '${humidity.toString().padLeft(2, '0')}%';

  /// Formats daylight hours (e.g. "8hr")
  static String formatDaylightHours() => '8hr';
}
