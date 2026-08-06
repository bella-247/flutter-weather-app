import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../utils/weather_ui_mapper.dart';

class WeatherMetricsRow extends StatelessWidget {
  final WeatherModel weather;

  const WeatherMetricsRow({
    super.key,
    required this.weather,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Wind Speed Metric
          _buildMetricItem(
            icon: Icons.air_rounded,
            value: WeatherUiMapper.formatWindSpeed(weather.windSpeed),
          ),

          // Humidity / Rain Metric
          _buildMetricItem(
            icon: Icons.water_drop_outlined,
            value: WeatherUiMapper.formatHumidity(weather.relativeHumidity),
          ),

          // Daylight Hours / Sun Metric
          _buildMetricItem(
            icon: Icons.wb_sunny_outlined,
            value: WeatherUiMapper.formatDaylightHours(),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem({
    required IconData icon,
    required String value,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: Colors.white,
          size: 20,
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}
