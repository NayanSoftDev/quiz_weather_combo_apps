import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class WeatherData {
  final String cityName;
  final double temperature;
  final String condition;
  final String iconUrl;
  final int humidity;
  final double windSpeed;
  final String description;
  final int pressure;
  final double feelsLike;
  final int visibility;

  WeatherData({
    required this.cityName,
    required this.temperature,
    required this.condition,
    required this.iconUrl,
    required this.humidity,
    required this.windSpeed,
    required this.description,
    required this.pressure,
    required this.feelsLike,
    required this.visibility,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      cityName: json['name'],
      temperature: (json['main']['temp'] - 273.15).toDouble(),
      condition: json['weather'][0]['main'],
      iconUrl: 'https://openweathermap.org/img/wn/${json['weather'][0]['icon']}@2x.png',
      humidity: json['main']['humidity'],
      windSpeed: json['wind']['speed'].toDouble(),
      description: json['weather'][0]['description'],
      pressure: json['main']['pressure'],
      feelsLike: (json['main']['feels_like'] - 273.15).toDouble(),
      visibility: json['visibility'] ~/ 100,
    );
  }


  factory WeatherData.fakeData(String cityName) {

    final hash = cityName.hashCode.abs();

    final conditions = ['Clear', 'Clouds', 'Rain', 'Snow', 'Mist', 'Thunderstorm'];
    final icons = {
      'Clear': 'https://openweathermap.org/img/wn/01d@2x.png',
      'Clouds': 'https://openweathermap.org/img/wn/03d@2x.png',
      'Rain': 'https://openweathermap.org/img/wn/09d@2x.png',
      'Snow': 'https://openweathermap.org/img/wn/13d@2x.png',
      'Mist': 'https://openweathermap.org/img/wn/50d@2x.png',
      'Thunderstorm': 'https://openweathermap.org/img/wn/11d@2x.png',
    };

    final condition = conditions[hash % conditions.length];

    return WeatherData(
      cityName: cityName,
      temperature: 20.0 + (hash % 25).toDouble(),
      condition: condition,
      iconUrl: icons[condition]!,
      humidity: 30 + (hash % 60),
      windSpeed: 1.0 + (hash % 15).toDouble(),
      description: _getDescription(condition),
      pressure: 1000 + (hash % 50),
      feelsLike: 22.0 + (hash % 20).toDouble(),
      visibility: 5 + (hash % 15),
    );
  }

  static String _getDescription(String condition) {
    switch (condition) {
      case 'Clear':
        return 'clear sky';
      case 'Clouds':
        return 'few clouds';
      case 'Rain':
        return 'moderate rain';
      case 'Snow':
        return 'light snow';
      case 'Mist':
        return 'mist';
      case 'Thunderstorm':
        return 'thunderstorm with light rain';
      default:
        return 'moderate clouds';
    }
  }

  Color get conditionColor {
    switch (condition) {
      case 'Clear':
        return Colors.orange;
      case 'Clouds':
        return Colors.blueGrey;
      case 'Rain':
        return Colors.blue;
      case 'Snow':
        return Colors.cyan;
      case 'Thunderstorm':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData get conditionIcon {
    switch (condition) {
      case 'Clear':
        return Icons.wb_sunny;
      case 'Clouds':
        return Icons.cloud;
      case 'Rain':
        return Icons.beach_access;
      case 'Snow':
        return Icons.ac_unit;
      case 'Thunderstorm':
        return Icons.flash_on;
      default:
        return Icons.cloud;
    }
  }
}