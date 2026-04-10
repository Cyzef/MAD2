import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  final String apiKey = 'fbe0469c1e53df4fe431c5724bfe6d06';

  Future<Map<String, dynamic>> getWeather(String city) async {
    final url = Uri.parse(
        "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return {
        "temp": data['main']['temp'],
        "humidity": data['main']['humidity'],
        "description": data['weather'][0]['main']
      };
    } else {
      throw Exception("Failed to load weather");
    }
  }

  Future<Map<String, dynamic>> getWeatherByCoordinates(double lat, double lon) async {
    final url = Uri.parse(
        "https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lon&appid=$apiKey&units=metric");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return {
        "city": data['name'] ?? "Unknown",
        "temp": data['main']['temp'],
        "humidity": data['main']['humidity'],
        "description": data['weather'][0]['main']
      };
    } else {
      throw Exception("Failed to load weather");
    }
  }
}
