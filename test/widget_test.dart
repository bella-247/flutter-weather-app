import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/models/weather_model.dart';
import 'package:weather_app/models/hourly_forecast_item.dart';
import 'package:weather_app/utils/weather_ui_mapper.dart';

void main() {
  test('WeatherModel fromJson parses raw data correctly', () {
    final mockJson = {
      "latitude": 8.963093,
      "longitude": 38.738117,
      "current": {
        "time": "2026-08-06T05:15",
        "interval": 900,
        "temperature_2m": 29.0,
        "relative_humidity_2m": 2,
        "apparent_temperature": 29.5,
        "precipitation": 0.00,
        "weather_code": 63,
        "wind_speed_10m": 11.0,
        "wind_direction_10m": 321
      }
    };

    final weather = WeatherModel.fromJson(mockJson);
    expect(weather.temperature, 29.0);
    expect(weather.relativeHumidity, 2);
    expect(weather.windSpeed, 11.0);
    expect(weather.weatherCode, 63);
    expect(weather.locationName, 'Addis Ababa, Ethiopia');
  });

  test('WeatherUiMapper formats and maps correctly', () {
    expect(WeatherUiMapper.formatWindSpeed(11.4), '11km/hr');
    expect(WeatherUiMapper.formatHumidity(2), '02%');
    expect(WeatherUiMapper.formatHumidity(84), '84%');
    expect(WeatherUiMapper.getConditionHeadline(63, 0.0), 'Expect high rain today.');
    expect(WeatherUiMapper.getHeroAsset(0), 'assets/images/weather_sunny.png');
    expect(WeatherUiMapper.getHeroAsset(1), 'assets/images/weather_partly_cloudy.png');
    expect(WeatherUiMapper.getHeroAsset(63), 'assets/images/weather_cloud_rain.png');
    expect(WeatherUiMapper.getHeroAsset(51), 'assets/images/weather_sun_cloud_rain.png');
    expect(WeatherUiMapper.getConditionTitle(0), 'Clear Sky');
  });

  test('HourlyForecastItem toJson and fromJson serialization', () {
    final item = HourlyForecastItem(
      timeLabel: '5pm',
      temperature: 28,
      imageAsset: 'assets/images/weather_sun_cloud_rain.png',
      timestamp: DateTime.parse('2026-08-06 17:00:00'),
    );

    final json = item.toJson();
    final restored = HourlyForecastItem.fromJson(json);

    expect(restored.timeLabel, '5pm');
    expect(restored.temperature, 28);
    expect(restored.imageAsset, 'assets/images/weather_sun_cloud_rain.png');
  });
}
