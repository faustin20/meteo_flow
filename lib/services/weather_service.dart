import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';
import '../models/daily_forecast.dart';
import '../utils/constants.dart';

class WeatherService {
  Future<Weather> getCurrentWeather(String city) async {
    final url = Uri.parse('$baseUrl/weather?q=$city&appid=$apiKey');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return Weather.fromJson(json.decode(response.body));
    } else {
      throw Exception('Ville non trouvée');
    }
  }

  Future<Weather> getCurrentWeatherByLatLon(double lat, double lon) async {
    final url = Uri.parse('$baseUrl/weather?lat=$lat&lon=$lon&appid=$apiKey');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return Weather.fromJson(json.decode(response.body));
    } else {
      throw Exception('Impossible de récupérer la météo');
    }
  }

  Future<List<DailyForecast>> getFiveDayForecast(String city) async {
    final url = Uri.parse('$baseUrl/forecast?q=$city&appid=$apiKey');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      List<DailyForecast> forecasts = [];
      Map<String, DailyForecast> dailyMap = {};

      for (var item in data['list']) {
        DateTime date = DateTime.fromMillisecondsSinceEpoch(item['dt'] * 1000);
        String dateKey = "${date.year}-${date.month}-${date.day}";

        if (!dailyMap.containsKey(dateKey)) {
          dailyMap[dateKey] = DailyForecast.fromJson(item);
        }
      }

      forecasts = dailyMap.values.take(5).toList();
      return forecasts;
    } else {
      throw Exception('Impossible de récupérer les prévisions');
    }
  }
}