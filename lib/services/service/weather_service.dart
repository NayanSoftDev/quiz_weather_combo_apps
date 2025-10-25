import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/weather_model.dart';

class WeatherService {
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String _apiKey = 'your_api_key_here'; // আপনার API Key এখানে দিন

  // Real API দিয়ে Weather Data Fetch করা
  Future<WeatherData> getWeatherFromAPI(String cityName) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/weather?q=$cityName&appid=$_apiKey'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return WeatherData.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        throw Exception('City "$cityName" not found. Please check the spelling.');
      } else if (response.statusCode == 401) {
        throw Exception('Invalid API key. Please check your OpenWeatherMap API key.');
      } else {
        throw Exception('Failed to load weather data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Network error: Please check your internet connection.');
    }
  }

  // Fake API দিয়ে Weather Data Generate করা
  Future<WeatherData> getWeatherFromFakeAPI(String cityName) async {
    // Network Call এর মতো Feel করার জন্য Delay
    await Future.delayed(const Duration(seconds: 2));

    // City Name Validate করা
    if (cityName.trim().isEmpty) {
      throw Exception('Please enter a city name');
    }

    // Special Case Handling - Popular Cities
    final normalizedCityName = cityName.trim().toLowerCase();

    // কিছু Popular City এর জন্য Predefined Data
    final popularCities = {
      'dhaka': WeatherData.fakeData('Dhaka')._copyWith(temperature: 28.5, condition: 'Clouds'),
      'chittagong': WeatherData.fakeData('Chittagong')._copyWith(temperature: 29.0, condition: 'Clear'),
      'london': WeatherData.fakeData('London')._copyWith(temperature: 15.0, condition: 'Rain'),
      'new york': WeatherData.fakeData('New York')._copyWith(temperature: 22.0, condition: 'Clear'),
      'tokyo': WeatherData.fakeData('Tokyo')._copyWith(temperature: 18.0, condition: 'Clouds'),
      'paris': WeatherData.fakeData('Paris')._copyWith(temperature: 17.0, condition: 'Clear'),
    };

    if (popularCities.containsKey(normalizedCityName)) {
      return popularCities[normalizedCityName]!;
    }

    // অন্য City এর জন্য Fake Data Generate করা
    return WeatherData.fakeData(cityName.trim());
  }

  // Main Method - Real API Fail হলে Fake API ব্যবহার করবে
  Future<WeatherData> getWeather(String cityName, {bool useRealAPI = true}) async {
    if (useRealAPI) {
      try {
        return await getWeatherFromAPI(cityName);
      } catch (e) {
        // Real API Fail হলে Fake API ব্যবহার করা
        print('Real API failed: $e, using fake API');
        return await getWeatherFromFakeAPI(cityName);
      }
    } else {
      // সরাসরি Fake API ব্যবহার করা
      return await getWeatherFromFakeAPI(cityName);
    }
  }
}

// WeatherData কে Extend করে CopyWith Method যোগ করা
extension WeatherDataCopyWith on WeatherData {
  WeatherData _copyWith({
    String? cityName,
    double? temperature,
    String? condition,
    String? iconUrl,
    int? humidity,
    double? windSpeed,
    String? description,
    int? pressure,
    double? feelsLike,
    int? visibility,
  }) {
    return WeatherData(
      cityName: cityName ?? this.cityName,
      temperature: temperature ?? this.temperature,
      condition: condition ?? this.condition,
      iconUrl: iconUrl ?? this.iconUrl,
      humidity: humidity ?? this.humidity,
      windSpeed: windSpeed ?? this.windSpeed,
      description: description ?? this.description,
      pressure: pressure ?? this.pressure,
      feelsLike: feelsLike ?? this.feelsLike,
      visibility: visibility ?? this.visibility,
    );
  }
}