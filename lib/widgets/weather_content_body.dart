import 'package:flutter/material.dart';
import '../models/hourly_forecast_item.dart';
import '../models/weather_model.dart';
import 'hourly_forecast_list.dart';
import 'weather_header.dart';
import 'weather_hero_display.dart';
import 'weather_metrics_row.dart';

class WeatherContentBody extends StatelessWidget {
  final WeatherModel weather;
  final List<HourlyForecastItem> hourlyForecast;
  final Future<void> Function() onRefresh;

  const WeatherContentBody({
    super.key,
    required this.weather,
    required this.hourlyForecast,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: const Color(0xFFE58737),
      backgroundColor: const Color(0xFF1E2130),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    WeatherHeader(
                      locationName: weather.locationName,
                      onMenuTap: () => _showSnackBar(context, 'Menu tapped'),
                      onCalendarTap: () => _showSnackBar(context, 'Calendar tapped'),
                    ),
                    const SizedBox(height: 10),
                    WeatherHeroDisplay(weather: weather),
                    const SizedBox(height: 20),
                    WeatherMetricsRow(weather: weather),
                    const SizedBox(height: 24),
                    HourlyForecastList(items: hourlyForecast),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 1)),
    );
  }
}
