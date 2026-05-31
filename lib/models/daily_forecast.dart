class DailyForecast {
  final DateTime date;
  final double _minTemp;
  final double _maxTemp;
  final String description;
  final String icon;

  DailyForecast({
    required this.date,
    required double minTemp,
    required double maxTemp,
    required this.description,
    required this.icon,
  })  : _minTemp = minTemp,
        _maxTemp = maxTemp;

  factory DailyForecast.fromJson(Map<String, dynamic> json) {
    return DailyForecast(
      date: DateTime.fromMillisecondsSinceEpoch(json['dt'] * 1000),
      minTemp: json['main']['temp_min'].toDouble(),
      maxTemp: json['main']['temp_max'].toDouble(),
      description: json['weather'][0]['description'],
      icon: json['weather'][0]['icon'],
    );
  }

  double get minTemp => _minTemp - 273.15;
  double get maxTemp => _maxTemp - 273.15;
}