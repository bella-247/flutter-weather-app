import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherApiService {
  static const String endpointUrl =
      'https://api.open-meteo.com/v1/forecast?latitude=8.9806&longitude=38.7578&current=temperature_2m,relative_humidity_2m,apparent_temperature,precipitation,weather_code,wind_speed_10m,wind_direction_10m';

  final http.Client _client;

  WeatherApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Fetches live weather data from Open-Meteo API
  Future<WeatherModel> fetchCurrentWeather({String locationName = "Addis Ababa, Ethiopia"}) async {
    try {
      final response = await _client.get(Uri.parse(endpointUrl)).timeout(
            const Duration(seconds: 10),
          );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return WeatherModel.fromJson(data, locationName: locationName);
      } else {
        throw Exception('Failed to load weather data (Status: ${response.statusCode})');
      }
    } catch (e) {
      rethrow;
    }
  }
}
