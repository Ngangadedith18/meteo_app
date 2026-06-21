import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';
import '../models/forecast_model.dart';

class WeatherService {
  static const String _apiKey = '3d6af80e15b5d27de2c87285343ede84';
  static const String _baseUrl =
      'https://api.openweathermap.org/data/2.5';

  Future<Weather> fetchWeather(String city) async {
    final uri = Uri.parse(
      '$_baseUrl/weather?q=${Uri.encodeComponent(city)}&appid=$_apiKey&units=metric&lang=fr',
    );

    try {
      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 10));

      switch (response.statusCode) {
        case 200:
          final data = jsonDecode(response.body) as Map<String, dynamic>;
          return Weather.fromJson(data);
        case 401:
          throw Exception('Clé API invalide.');
        case 404:
          throw Exception('Ville "$city" introuvable.');
        case 429:
          throw Exception('Limite de requêtes atteinte.');
        default:
          throw Exception('Erreur serveur (${response.statusCode}).');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<ForecastModel> fetchForecast(String city) async {
    final uri = Uri.parse(
      '$_baseUrl/forecast?q=${Uri.encodeComponent(city)}&appid=$_apiKey&units=metric&lang=fr',
    );

    try {
      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 10));

      switch (response.statusCode) {
        case 200:
          final data = jsonDecode(response.body) as Map<String, dynamic>;
          return ForecastModel.fromJson(data);
        case 401:
          throw Exception('Clé API invalide.');
        case 404:
          throw Exception('Ville "$city" introuvable.');
        case 429:
          throw Exception('Limite de requêtes atteinte.');
        default:
          throw Exception('Erreur serveur (${response.statusCode}).');
      }
    } catch (e) {
      rethrow;
    }
  }
}