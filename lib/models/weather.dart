class Weather {
  final String cityName;
  final String country;
  final double _temp;
  final double _feelsLike;
  final String description;
  final String icon;
  final int humidity;
  final double _windSpeed;
  final int pressure;

  Weather({
    required this.cityName,
    required this.country,
    required double temp,
    required double feelsLike,
    required this.description,
    required this.icon,
    required this.humidity,
    required double windSpeed,
    required this.pressure,
  })  : _temp = temp,
        _feelsLike = feelsLike,
        _windSpeed = windSpeed;

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      cityName: json['name'],
      country: json['sys']['country'] ?? '',
      temp: json['main']['temp'].toDouble(),
      feelsLike: json['main']['feels_like'].toDouble(),
      description: json['weather'][0]['description'],
      icon: json['weather'][0]['icon'],
      humidity: json['main']['humidity'],
      windSpeed: json['wind']['speed'].toDouble(),
      pressure: json['main']['pressure'],
    );
  }

  double get temp => _temp - 273.15;
  double get feelsLike => _feelsLike - 273.15;
  double get windSpeed => _windSpeed;
}