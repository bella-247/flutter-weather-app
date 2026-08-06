import 'package:flutter/material.dart';
import 'models/hourly_forecast_item.dart';
import 'models/weather_model.dart';
import 'services/secure_storage_service.dart';
import 'services/weather_api_service.dart';
import 'widgets/custom_bottom_nav_bar.dart';
import 'widgets/weather_content_body.dart';
import 'widgets/weather_error_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherApiService _apiService = WeatherApiService();
  final SecureStorageService _storageService = SecureStorageService();

  WeatherModel? _weatherData;
  List<HourlyForecastItem> _hourlyForecast = [];
  bool _isLoading = true;
  String? _errorMessage;
  int _currentNavIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadWeatherData();
  }

  Future<void> _loadWeatherData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final liveWeather = await _apiService.fetchCurrentWeather(
        locationName: "Addis Ababa, Ethiopia",
      );
      await _storageService.cacheWeatherReading(liveWeather);
      final hourlyItems = await _storageService.getDisplayHourlyForecast(liveWeather);

      setState(() {
        _weatherData = liveWeather;
        _hourlyForecast = hourlyItems;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Could not load live weather data. Tap to retry.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141522),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1E2130), Color(0xFF13141F), Color(0xFF0F1018)],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: _buildBodyContent(),
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        selectedIndex: _currentNavIndex,
        onTabSelected: (index) => setState(() => _currentNavIndex = index),
      ),
    );
  }

  Widget _buildBodyContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFE58737)),
      );
    }
    if (_errorMessage != null && _weatherData == null) {
      return WeatherErrorView(
        errorMessage: _errorMessage!,
        onRetry: _loadWeatherData,
      );
    }
    return WeatherContentBody(
      weather: _weatherData!,
      hourlyForecast: _hourlyForecast,
      onRefresh: _loadWeatherData,
    );
  }
}
