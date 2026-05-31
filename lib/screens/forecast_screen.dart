import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/daily_forecast.dart';
import '../services/weather_service.dart';

class ForecastScreen extends StatefulWidget {
  final String city;
  const ForecastScreen({super.key, required this.city});

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  final WeatherService _service = WeatherService();
  List<DailyForecast>? _forecasts;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadForecast();
  }

  Future<void> _loadForecast() async {
    try {
      final forecasts = await _service.getFiveDayForecast(widget.city);
      setState(() => _forecasts = forecasts);
    } catch (e) {
      setState(() => _error = "Impossible de charger les prévisions");
    } finally {
      setState(() => _loading = false);
    }
  }

  String _getDayName(DateTime date) {
    final now = DateTime.now();
    if (date.day == now.day && date.month == now.month) {
      return "Aujourd'hui";
    }
    return DateFormat('EEEE', 'fr_FR').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Prévisions - ${widget.city}"),
        backgroundColor: const Color(0xFF1E1E1E),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // === AUJOURD'HUI (Grande carte) ===
                      if (_forecasts != null && _forecasts!.isNotEmpty)
                        Card(
                          color: const Color(0xFF2A2A3A),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text("Aujourd'hui", style: TextStyle(fontSize: 18, color: Colors.grey)),
                                    Text(
                                      "${_forecasts![0].maxTemp.toStringAsFixed(0)}°C",
                                      style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      "${_forecasts![0].minTemp.toStringAsFixed(0)}°C",
                                      style: const TextStyle(fontSize: 24, color: Colors.grey),
                                    ),
                                  ],
                                ),
                                Image.network(
                                  "https://openweathermap.org/img/wn/${_forecasts![0].icon}@4x.png",
                                  width: 120,
                                ),
                              ],
                            ),
                          ),
                        ),

                      const SizedBox(height: 20),

                      // === LISTE DES JOURS SUIVANTS ===
                      ...List.generate(_forecasts?.length ?? 0, (index) {
                        final day = _forecasts![index];
                        return Card(
                          color: const Color(0xFF2A2A3A),
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            title: Text(
                              _getDayName(day.date),
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              day.description.toUpperCase(),
                              style: const TextStyle(color: Colors.grey),
                            ),
                            leading: Image.network(
                              "https://openweathermap.org/img/wn/${day.icon}@2x.png",
                              width: 50,
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "${day.maxTemp.toStringAsFixed(0)}°",
                                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  "${day.minTemp.toStringAsFixed(0)}°",
                                  style: const TextStyle(fontSize: 20, color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
    );
  }
}