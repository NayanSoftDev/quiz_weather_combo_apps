import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/providers/weather_provider.dart';
import '../widgets/weather_card.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController _cityController = TextEditingController();
  final FocusNode _cityFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _loadLastSearchedCity();
  }

  void _loadLastSearchedCity() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final lastCity = context.read<WeatherProvider>().lastSearchedCity;
      if (lastCity.isNotEmpty) {
        _cityController.text = lastCity;
      }
    });
  }

  @override
  void dispose() {
    _cityController.dispose();
    _cityFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Weather Forecast'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Consumer<WeatherProvider>(
            builder: (context, weatherProvider, child) {
              return IconButton(
                icon: Icon(
                  weatherProvider.usingRealAPI ? Icons.cloud : Icons.psychology,
                  color: Colors.white,
                ),
                onPressed: () {
                  _showAPISwitchDialog(weatherProvider);
                },
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Consumer<WeatherProvider>(
          builder: (context, weatherProvider, child) {
            return Column(
              children: [
                // Search Section
                _buildSearchSection(weatherProvider),
                const SizedBox(height: 20),

                // Search History
                if (weatherProvider.searchHistory.isNotEmpty)
                  _buildSearchHistory(weatherProvider),

                // Content Area
                Expanded(
                  child: _buildContent(weatherProvider),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSearchSection(WeatherProvider weatherProvider) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // API Status
            Row(
              children: [
                Icon(
                  weatherProvider.usingRealAPI ? Icons.cloud : Icons.psychology,
                  size: 16,
                  color: weatherProvider.usingRealAPI ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 6),
                Text(
                  weatherProvider.usingRealAPI ? 'Using Real Weather API' : 'Using Demo Data',
                  style: TextStyle(
                    fontSize: 12,
                    color: weatherProvider.usingRealAPI ? Colors.green : Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Search Input
            TextField(
              controller: _cityController,
              focusNode: _cityFocusNode,
              decoration: InputDecoration(
                labelText: 'Enter City Name',
                hintText: 'e.g., Dhaka, London, Tokyo',
                prefixIcon: const Icon(Icons.search, color: Colors.blue),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.grey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.blue, width: 2),
                ),
                filled: true,
                fillColor: Colors.white,
                suffixIcon: _cityController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.grey),
                  onPressed: () {
                    _cityController.clear();
                    weatherProvider.clearError();
                  },
                )
                    : null,
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: (value) => _searchWeather(weatherProvider),
            ),
            const SizedBox(height: 16),

            // Search Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _searchWeather(weatherProvider),
                icon: const Icon(Icons.search, size: 24),
                label: const Text(
                  'Search Weather',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                  shadowColor: Colors.blue.withOpacity(0.3),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchHistory(WeatherProvider weatherProvider) {
    return SizedBox(
      height: 50,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          const SizedBox(width: 8),
          ...weatherProvider.searchHistory.map((city) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Chip(
                label: Text(city),
                onDeleted: () => weatherProvider.removeFromHistory(city),
                deleteIcon: const Icon(Icons.close, size: 16),
                backgroundColor: Colors.blue.withOpacity(0.1),
                side: BorderSide.none,
              ),
            );
          }),
          if (weatherProvider.searchHistory.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ActionChip(
                label: const Text('Clear All'),
                onPressed: weatherProvider.clearHistory,
                backgroundColor: Colors.grey.withOpacity(0.1),
                side: BorderSide.none,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContent(WeatherProvider weatherProvider) {
    if (weatherProvider.isLoading) {
      return _buildLoadingIndicator();
    }

    if (weatherProvider.hasError) {
      return _buildErrorWidget(weatherProvider);
    }

    if (weatherProvider.weatherData != null) {
      return SingleChildScrollView(
        child: WeatherCard(
          weatherData: weatherProvider.weatherData!,
          usingRealAPI: weatherProvider.usingRealAPI,
        ),
      );
    }

    return _buildInitialState();
  }

  Widget _buildLoadingIndicator() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 80,
            height: 80,
            child: CircularProgressIndicator(
              strokeWidth: 6,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade400),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Fetching Weather Data...',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 10),
          Text(
            'Searching for "${_cityController.text}"',
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(WeatherProvider weatherProvider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: Colors.red.shade400,
            ),
            const SizedBox(height: 20),
            Text(
              'Oops! Something went wrong',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.red.shade400,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              weatherProvider.error,
              style: const TextStyle(fontSize: 16, color: Colors.black54),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _searchWeather(weatherProvider),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try Again'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(width: 16),
                OutlinedButton.icon(
                  onPressed: () => weatherProvider.clearError(),
                  icon: const Icon(Icons.clear),
                  label: const Text('Dismiss'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitialState() {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud,
              size: 120,
              color: Colors.blue.withOpacity(0.3),
            ),
            const SizedBox(height: 20),
            const Text(
              'Weather Forecast',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Enter a city name to get current\nweather information',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            const Text(
              'Try searching for:',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['Dhaka', 'London', 'Tokyo', 'New York', 'Paris']
                  .map((city) => ActionChip(
                label: Text(city),
                onPressed: () {
                  _cityController.text = city;
                  _searchWeather(context.read<WeatherProvider>());
                },
                backgroundColor: Colors.blue.withOpacity(0.1),
              ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _searchWeather(WeatherProvider weatherProvider) {
    final cityName = _cityController.text.trim();
    if (cityName.isEmpty) {
      weatherProvider.fetchWeather('', useRealAPI: false);
      return;
    }

    // Keyboard Close করা
    _cityFocusNode.unfocus();

    // Weather Data Fetch করা
    weatherProvider.fetchWeather(cityName, useRealAPI: weatherProvider.usingRealAPI);
  }

  void _showAPISwitchDialog(WeatherProvider weatherProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('API Settings'),
        content: const Text(
          'Choose between real weather data from OpenWeatherMap API or demo data for testing.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              weatherProvider.toggleAPI();
              Navigator.pop(context);

              // Show confirmation
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Now using ${weatherProvider.usingRealAPI ? 'Real API' : 'Demo Data'}',
                  ),
                  backgroundColor: weatherProvider.usingRealAPI ? Colors.green : Colors.orange,
                ),
              );
            },
            child: const Text('Switch API'),
          ),
        ],
      ),
    );
  }
}