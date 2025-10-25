import 'package:flutter/material.dart';
import '../../models/weather_model.dart';
import '../service/weather_service.dart';

class WeatherProvider with ChangeNotifier {
  final WeatherService _weatherService = WeatherService();

  WeatherData? _weatherData;
  bool _isLoading = false;
  String _error = '';
  String _lastSearchedCity = '';
  bool _usingRealAPI = true;
  List<String> _searchHistory = [];

  WeatherData? get weatherData => _weatherData;
  bool get isLoading => _isLoading;
  String get error => _error;
  bool get hasError => _error.isNotEmpty;
  String get lastSearchedCity => _lastSearchedCity;
  bool get usingRealAPI => _usingRealAPI;
  List<String> get searchHistory => _searchHistory;

  Future<void> fetchWeather(String cityName, {bool useRealAPI = true}) async {
    _isLoading = true;
    _error = '';
    _usingRealAPI = useRealAPI;
    notifyListeners();

    try {
      _weatherData = await _weatherService.getWeather(cityName, useRealAPI: useRealAPI);
      _lastSearchedCity = cityName;

      // Search History এ Add করা
      if (!_searchHistory.contains(cityName)) {
        _searchHistory.insert(0, cityName);
        if (_searchHistory.length > 5) {
          _searchHistory.removeLast();
        }
      }
    } catch (e) {
      _error = e.toString();
      _weatherData = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void toggleAPI() {
    _usingRealAPI = !_usingRealAPI;
    notifyListeners();
  }

  void clearError() {
    _error = '';
    notifyListeners();
  }

  void clearHistory() {
    _searchHistory.clear();
    notifyListeners();
  }

  void removeFromHistory(String cityName) {
    _searchHistory.remove(cityName);
    notifyListeners();
  }
}