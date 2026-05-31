import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryItem {
  final String city;
  final double temp;
  final String date;
  final String? icon;

  HistoryItem({
    required this.city,
    required this.temp,
    required this.date,
    this.icon,
  });

  Map<String, dynamic> toJson() => {
        'city': city,
        'temp': temp,
        'date': date,
        'icon': icon,
      };

  factory HistoryItem.fromJson(Map<String, dynamic> json) => HistoryItem(
        city: json['city'],
        temp: json['temp'].toDouble(),
        date: json['date'],
        icon: json['icon'],
      );
}

class StorageService {
  static const String _historyKey = 'search_history';

  Future<List<HistoryItem>> getSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_historyKey);
    if (data == null) return [];

    final List<dynamic> jsonList = json.decode(data);
    return jsonList.map((e) => HistoryItem.fromJson(e)).toList();
  }

  Future<void> addToHistory(String city, double temp, {String? icon}) async {
    final prefs = await SharedPreferences.getInstance();
    List<HistoryItem> history = await getSearchHistory();

    // Ajouter en premier (le plus récent)
    history.insert(
      0,
      HistoryItem(
        city: city,
        temp: temp,
        date: DateTime.now().toString().substring(0, 10), // YYYY-MM-DD
        icon: icon,
      ),
    );

    // Garder seulement les 10 dernières recherches
    if (history.length > 10) history = history.sublist(0, 10);

    final String encoded = json.encode(history.map((e) => e.toJson()).toList());
    await prefs.setString(_historyKey, encoded);
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
  }
}