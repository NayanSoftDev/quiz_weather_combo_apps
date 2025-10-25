import 'package:flutter/material.dart';
import '../../models/weather_model.dart';

class WeatherCard extends StatelessWidget {
  final WeatherData weatherData;
  final bool usingRealAPI;

  const WeatherCard({
    super.key,
    required this.weatherData,
    required this.usingRealAPI,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              weatherData.conditionColor.withOpacity(0.1),
              weatherData.conditionColor.withOpacity(0.3),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              // API Source Indicator
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: usingRealAPI ? Colors.green.withOpacity(0.2) : Colors.orange.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: usingRealAPI ? Colors.green : Colors.orange,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      usingRealAPI ? Icons.cloud : Icons.psychology,
                      size: 16,
                      color: usingRealAPI ? Colors.green : Colors.orange,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      usingRealAPI ? 'Real API' : 'Demo Data',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: usingRealAPI ? Colors.green : Colors.orange,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // City Name
              Text(
                weatherData.cityName,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 20),

              // Weather Icon and Temperature
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Weather Icon
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: weatherData.conditionColor.withOpacity(0.1),
                    ),
                    child: Stack(
                      children: [
                        Center(
                          child: Image.network(
                            weatherData.iconUrl,
                            width: 80,
                            height: 80,
                            errorBuilder: (context, error, stackTrace) =>
                                Icon(weatherData.conditionIcon, size: 60, color: weatherData.conditionColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),

                  // Temperature
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${weatherData.temperature.toStringAsFixed(1)}°C',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        'Feels like ${weatherData.feelsLike.toStringAsFixed(1)}°C',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Weather Condition
              Text(
                '${weatherData.condition} • ${weatherData.description}',
                style: const TextStyle(
                  fontSize: 20,
                  color: Colors.black54,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),

              // Weather Details Grid
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildDetailCard(
                    icon: Icons.water_drop,
                    value: '${weatherData.humidity}%',
                    label: 'Humidity',
                    color: Colors.blue,
                  ),
                  _buildDetailCard(
                    icon: Icons.air,
                    value: '${weatherData.windSpeed} m/s',
                    label: 'Wind Speed',
                    color: Colors.green,
                  ),
                  _buildDetailCard(
                    icon: Icons.speed,
                    value: '${weatherData.pressure} hPa',
                    label: 'Pressure',
                    color: Colors.orange,
                  ),
                  _buildDetailCard(
                    icon: Icons.visibility,
                    value: '${weatherData.visibility} km',
                    label: 'Visibility',
                    color: Colors.purple,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}