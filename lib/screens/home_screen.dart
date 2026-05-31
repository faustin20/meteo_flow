import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';
import 'forecast_screen.dart';
import 'history_screen.dart';
import 'image_picker_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _weatherService = WeatherService();
  final LocationService _locationService = LocationService();
  final StorageService _storageService = StorageService();

  Weather? _weather;
  bool _isLoading = true;
  String? _errorMessage;
  String? _currentBackgroundPath;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoading = true);
    try {
      Position? position = await _locationService.getCurrentPosition();
      if (position != null) {
        Weather weather = await _weatherService.getCurrentWeatherByLatLon(
            position.latitude, position.longitude);
        setState(() => _weather = weather);
        await _storageService.addToHistory(weather.cityName, weather.temp, icon: weather.icon);
        await _loadBackground();
      } else {
        await _loadDefaultWeather();
      }
    } catch (e) {
      await _loadDefaultWeather();
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadDefaultWeather() async {
    try {
      Weather weather = await _weatherService.getCurrentWeather("Cayes");
      setState(() => _weather = weather);
      await _loadBackground();
    } catch (e) {
      setState(() => _errorMessage = "Erreur de chargement");
    }
  }

  Future<void> _searchCity(String cityName) async {
    if (cityName.trim().isEmpty) return;
    setState(() => _isLoading = true);
    try {
      Weather weather = await _weatherService.getCurrentWeather(cityName.trim());
      setState(() => _weather = weather);
      await _storageService.addToHistory(weather.cityName, weather.temp, icon: weather.icon);
      await _loadBackground();
    } catch (e) {
      setState(() => _errorMessage = "Ville non trouvée");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadBackground() async {
    if (_weather == null) return;
    String? path = await _getBackgroundForCity(_weather!.cityName);
    setState(() => _currentBackgroundPath = path);
  }

  Future<String?> _getBackgroundForCity(String cityName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String key = 'background_${cityName.toLowerCase().replaceAll(" ", "_").replaceAll("les_", "")}';
      return prefs.getString(key);
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _weather == null
          ? Container(
              color: const Color(0xFF1E3A8A),
              child: const Center(child: CircularProgressIndicator(color: Colors.white)),
            )
          : FutureBuilder<String?>(
              future: _getBackgroundForCity(_weather!.cityName),
              builder: (context, snapshot) {
                String? bgPath = snapshot.data;

                return Container(
                  width: double.infinity,
                  height: double.infinity,           // Prend tout l'écran
                  decoration: BoxDecoration(
                    image: bgPath != null
                        ? DecorationImage(
                            image: FileImage(File(bgPath)),
                            fit: BoxFit.cover,       // Couvre tout l'écran
                          )
                        : null,
                    color: const Color(0xFF1E3A8A), // Couleur bleue par défaut
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4), // Overlay pour lisibilité
                    ),
                    child: SafeArea(
                      child: _isLoading
                          ? const Center(child: CircularProgressIndicator(color: Colors.white))
                          : _errorMessage != null
                              ? _buildError()
                              : _buildMainContent(),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ImagePickerScreen(cityName: _weather?.cityName ?? "Ville")),
          );
          await _loadBackground(); // Rafraîchit le fond après retour
        },
        child: const Icon(Icons.image, color: Colors.black87),
      ),
    );
  }

  Widget _buildMainContent() {
    if (_weather == null) return const Center(child: Text("Aucune donnée", style: TextStyle(color: Colors.white)));

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Meteoflow", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
              Row(
                children: [
                  IconButton(icon: const Icon(Icons.history, color: Colors.white, size: 28), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen()))),
                  IconButton(icon: const Icon(Icons.my_location, color: Colors.white, size: 28), onPressed: _getCurrentLocation),
                  IconButton(icon: const Icon(Icons.search, color: Colors.white, size: 28), onPressed: _showSearchDialog),
                ],
              ),
            ],
          ),

          const SizedBox(height: 40),

          Text("${_weather!.cityName}, ${_weather!.country}", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w500, color: Colors.white)),
          const SizedBox(height: 8),
          Text("${_weather!.temp.toStringAsFixed(1)}°C", style: const TextStyle(fontSize: 92, fontWeight: FontWeight.w300, color: Colors.white, height: 1)),
          Text(_weather!.description.toUpperCase(), style: const TextStyle(fontSize: 24, color: Colors.white70)),

          const SizedBox(height: 50),

          _infoBar(Icons.water_drop, "Humidité", "${_weather!.humidity}%"),
          const SizedBox(height: 16),
          _infoBar(Icons.air, "Vent", "${_weather!.windSpeed.toStringAsFixed(1)} km/h"),
          const SizedBox(height: 16),
          _infoBar(Icons.speed, "Pression", "${_weather!.pressure} hPa"),

          const SizedBox(height: 60),

          Center(
            child: ElevatedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ForecastScreen(city: _weather!.cityName))),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.15),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: const Text("Prévision 5 jours", style: TextStyle(fontSize: 18)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoBar(IconData icon, String title, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 32),
          const SizedBox(width: 20),
          Text(title, style: const TextStyle(fontSize: 20, color: Colors.white)),
          const Spacer(),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.cloud_off, size: 80, color: Colors.white70),
          const SizedBox(height: 20),
          Text(_errorMessage!, style: const TextStyle(color: Colors.white, fontSize: 18), textAlign: TextAlign.center),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            icon: const Icon(Icons.refresh),
            label: const Text("Réessayer"),
            onPressed: _getCurrentLocation,
          ),
        ],
      ),
    );
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Rechercher une ville"),
        content: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(hintText: "Ex: Paris, London..."),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler")),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _searchCity(_searchController.text);
            },
            child: const Text("Rechercher"),
          ),
        ],
      ),
    );
  }
}