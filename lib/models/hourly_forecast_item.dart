class HourlyForecastItem {
  final String timeLabel; // e.g. "Now", "5pm", "6pm", "7pm"
  final int temperature;  // e.g. 29, 28, 27
  final String imageAsset;
  final DateTime timestamp;
  final bool isCurrent;

  HourlyForecastItem({
    required this.timeLabel,
    required this.temperature,
    required this.imageAsset,
    required this.timestamp,
    this.isCurrent = false,
  });

  factory HourlyForecastItem.fromJson(Map<String, dynamic> json) {
    return HourlyForecastItem(
      timeLabel: json['timeLabel'] as String? ?? 'Now',
      temperature: (json['temperature'] as num?)?.toInt() ?? 29,
      imageAsset: json['imageAsset'] as String? ?? 'assets/images/weather_sun_cloud_rain.png',
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'].toString()) ?? DateTime.now()
          : DateTime.now(),
      isCurrent: json['isCurrent'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'timeLabel': timeLabel,
      'temperature': temperature,
      'imageAsset': imageAsset,
      'timestamp': timestamp.toIso8601String(),
      'isCurrent': isCurrent,
    };
  }
}
