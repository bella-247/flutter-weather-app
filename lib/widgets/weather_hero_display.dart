import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../utils/weather_ui_mapper.dart';

class WeatherHeroDisplay extends StatelessWidget {
  final WeatherModel weather;

  const WeatherHeroDisplay({
    super.key,
    required this.weather,
  });

  @override
  Widget build(BuildContext context) {
    final isDay = weather.time.hour >= 6 && weather.time.hour < 19;
    final heroAsset = WeatherUiMapper.getHeroAsset(weather.weatherCode, isDay: isDay);
    final headline = WeatherUiMapper.getConditionHeadline(
      weather.weatherCode,
      weather.precipitation,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 3D Weather Illustration with Warm Amber Glow Background
        SizedBox(
          height: 220,
          width: double.infinity,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Radial Glow Effect Behind Weather Art
              Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFE58737).withValues(alpha: 0.35),
                      const Color(0xFFD67329).withValues(alpha: 0.15),
                      Colors.transparent,
                    ],
                    radius: 0.75,
                  ),
                ),
              ),

              // 3D Weather Illustration with Soft Feathered Alpha Mask
              ShaderMask(
                shaderCallback: (Rect bounds) {
                  return const RadialGradient(
                    center: Alignment.center,
                    radius: 0.85,
                    colors: [
                      Colors.white,
                      Colors.white,
                      Color(0xCCFFFFFF),
                      Colors.transparent,
                    ],
                    stops: [0.0, 0.65, 0.85, 1.0],
                  ).createShader(bounds);
                },
                blendMode: BlendMode.dstIn,
                child: Image.asset(
                  heroAsset,
                  height: 190,
                  width: 230,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.wb_sunny_rounded,
                      size: 100,
                      color: Color(0xFFE58737),
                    );
                  },
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Main Temperature Display (e.g. 16° c)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${weather.temperature.round()}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 64,
                fontWeight: FontWeight.bold,
                height: 1.0,
                letterSpacing: -1.0,
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 2.0, left: 4.0),
              child: Text(
                '°',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w400,
                  height: 1.0,
                ),
              ),
            ),
            const SizedBox(width: 6),
            const Padding(
              padding: EdgeInsets.only(top: 14.0),
              child: Text(
                'c',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w500,
                  height: 1.0,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        // Weather Headline Subtitle (e.g. "Light drizzle expected today.")
        Text(
          headline,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.92),
            fontSize: 16,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}
