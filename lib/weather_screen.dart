import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  Map<String, dynamic>? _weatherData;
  bool _isLoading = false;
  String _error = '';
  String _city = 'Manila, Philippines';
  final TextEditingController _searchController = TextEditingController();
  double _latitude = 13.4088;
  double _longitude = 122.5615;

  @override
  void initState() {
    super.initState();
    _fetchWeather();
  }

  Future<void> _fetchWeather({String? city}) async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    if (city != null && city.isNotEmpty) {
      // Use Open-Meteo geocoding API to get lat/lon for the city
      try {
        final geoResp = await http.get(Uri.parse(
          'https://geocoding-api.open-meteo.com/v1/search?name=${Uri.encodeComponent(city)}&count=1&language=en&format=json',
        )).timeout(const Duration(seconds: 10));
        if (geoResp.statusCode == 200) {
          final geoData = json.decode(geoResp.body);
          if (geoData['results'] != null && geoData['results'].isNotEmpty) {
            _latitude = geoData['results'][0]['latitude'];
            _longitude = geoData['results'][0]['longitude'];
            _city = geoData['results'][0]['name'] + (geoData['results'][0]['country'] != null ? ', ${geoData['results'][0]['country']}' : '');
          } else {
            setState(() {
              _error = 'City not found.';
              _isLoading = false;
            });
            return;
          }
        } else {
          setState(() {
            _error = 'Failed to find city.';
            _isLoading = false;
          });
          return;
        }
      } catch (e) {
        setState(() {
          _error = 'Network error:  e.toString()';
          _isLoading = false;
        });
        return;
      }
    }

    try {
      final response = await http.get(Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=$_latitude&longitude=$_longitude&daily=weather_code,temperature_2m_max,temperature_2m_min,rain_sum,precipitation_hours&hourly=temperature_2m,weather_code,visibility,rain&current=weather_code,temperature_2m,is_day,rain&timezone=auto'
      )).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _weatherData = data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Failed to load weather data (Status: ${response.statusCode})';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Network error: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  IconData _getWeatherIcon(int weatherCode) {
    if (weatherCode == 0) return Icons.wb_sunny;
    if (weatherCode >= 1 && weatherCode <= 3) return Icons.cloud_queue;
    if (weatherCode >= 45 && weatherCode <= 48) return Icons.cloud;
    if (weatherCode >= 51 && weatherCode <= 67) return Icons.grain;
    if (weatherCode >= 71 && weatherCode <= 86) return Icons.ac_unit;
    if (weatherCode >= 95 && weatherCode <= 99) return Icons.thunderstorm;
    return Icons.cloud;
  }

  String _getWeatherCondition(int weatherCode) {
    if (weatherCode == 0) return 'Clear sky';
    if (weatherCode >= 1 && weatherCode <= 3) return 'Partly cloudy';
    if (weatherCode >= 45 && weatherCode <= 48) return 'Foggy';
    if (weatherCode >= 51 && weatherCode <= 55) return 'Drizzle';
    if (weatherCode >= 56 && weatherCode <= 57) return 'Freezing drizzle';
    if (weatherCode >= 61 && weatherCode <= 65) return 'Rain';
    if (weatherCode >= 66 && weatherCode <= 67) return 'Freezing rain';
    if (weatherCode >= 71 && weatherCode <= 75) return 'Snow';
    if (weatherCode >= 77 && weatherCode <= 77) return 'Snow grains';
    if (weatherCode >= 80 && weatherCode <= 82) return 'Rain showers';
    if (weatherCode >= 85 && weatherCode <= 86) return 'Snow showers';
    if (weatherCode >= 95 && weatherCode <= 95) return 'Thunderstorm';
    if (weatherCode >= 96 && weatherCode <= 99) return 'Thunderstorm with hail';
    return 'Unknown';
  }

  Widget _buildWeatherDetail(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final card = Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.blueAccent.withOpacity(0.3)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Search city (e.g. Tarlac)',
                            hintStyle: TextStyle(color: Colors.white54),
                            filled: true,
                            fillColor: const Color(0xFF232323),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                          ),
                          onSubmitted: (val) {
                            if (val.isNotEmpty) _fetchWeather(city: val);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () {
                          if (_searchController.text.isNotEmpty) {
                            FocusScope.of(context).unfocus();
                            _fetchWeather(city: _searchController.text);
                          }
                        },
                        icon: const Icon(Icons.search, color: Colors.tealAccent),
                      ),
                      IconButton(
                        onPressed: () => _fetchWeather(city: _city),
                        icon: const Icon(Icons.refresh, color: Colors.blueAccent),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (_isLoading)
                    const CircularProgressIndicator(color: Colors.tealAccent),
                  if (_error.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(_error, style: const TextStyle(color: Colors.redAccent, fontSize: 16)),
                    ),
                  if (!_isLoading && _error.isEmpty && _weatherData != null && _weatherData!['current'] != null) ...[
                    Icon(
                      _getWeatherIcon(_weatherData!['current']['weather_code'] ?? 0),
                      size: 64,
                      color: Colors.blueAccent,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _city,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${(_weatherData!['current']['temperature_2m'] ?? 0.0).toStringAsFixed(1)}°',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getWeatherCondition(_weatherData!['current']['weather_code'] ?? 0),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildWeatherDetail('Rain', '${(_weatherData!['current']['rain'] ?? 0.0).toStringAsFixed(1)} mm', Icons.water_drop, Colors.blueAccent),
                        _buildWeatherDetail('Visibility', '${(_weatherData!['hourly']?['visibility']?[0] ?? 0.0).toStringAsFixed(1)} km', Icons.visibility, Colors.grey),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
          if (constraints.maxHeight < 500) {
            return SingleChildScrollView(child: card);
          } else {
            return card;
          }
        },
      ),
    );
  }
} 