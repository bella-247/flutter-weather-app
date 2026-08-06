class WeatherModel {
  final double temperature;
  final int relativeHumidity;
  final double apparentTemperature;
  final double precipitation;
  final int weatherCode;
  final double windSpeed;
  final int windDirection;
  final DateTime time;
  final String locationName;

  WeatherModel({
    required this.temperature,
    required this.relativeHumidity,
    required this.apparentTemperature,
    required this.precipitation,
    required this.weatherCode,
    required this.windSpeed,
    required this.windDirection,
    required this.time,
    this.locationName = "Addis Ababa, Ethiopia",
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json, {String locationName = "Addis Ababa, Ethiopia"}) {
    final current = json['current'] as Map<String, dynamic>? ?? {};
    return WeatherModel(
      temperature: (current['temperature_2m'] as num?)?.toDouble() ?? 0.0,
      relativeHumidity: (current['relative_humidity_2m'] as num?)?.toInt() ?? 0,
      apparentTemperature: (current['apparent_temperature'] as num?)?.toDouble() ?? 0.0,
      precipitation: (current['precipitation'] as num?)?.toDouble() ?? 0.0,
      weatherCode: (current['weather_code'] as num?)?.toInt() ?? 0,
      windSpeed: (current['wind_speed_10m'] as num?)?.toDouble() ?? 0.0,
      windDirection: (current['wind_direction_10m'] as num?)?.toInt() ?? 0,
      time: current['time'] != null
          ? DateTime.tryParse(current['time'].toString()) ?? DateTime.now()
          : DateTime.now(),
      locationName: locationName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current': {
        'temperature_2m': temperature,
        'relative_humidity_2m': relativeHumidity,
        'apparent_temperature': apparentTemperature,
        'precipitation': precipitation,
        'weather_code': weatherCode,
        'wind_speed_10m': windSpeed,
        'wind_direction_10m': windDirection,
        'time': time.toIso8601String(),
      },
      'locationName': locationName,
    };
  }
}
