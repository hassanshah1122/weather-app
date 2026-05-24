import 'dart:convert';

import 'package:http/http.dart' as http;

class WeatherService {
  static const String apiKey = '1f8c8d33b00249549bd204908262205';

  static Future<Map<String, dynamic>> getWeather(String city) async {
    final query = city.trim();
    if (query.isEmpty) {
      throw Exception('Enter a city name first.');
    }

    final uri = Uri.https(
      'api.weatherapi.com',
      '/v1/current.json',
      {
        'key': apiKey,
        'q': query,
        'aqi': 'no',
      },
    );

    final response = await http.get(uri);
    final payload = jsonDecode(response.body);

    if (response.statusCode == 200 && payload is Map<String, dynamic>) {
      return payload;
    }

    if (payload is Map<String, dynamic>) {
      final error = payload['error'];
      if (error is Map<String, dynamic> && error['message'] is String) {
        throw Exception(error['message']);
      }
    }

    throw Exception('Unable to load weather data right now.');
  }
}
