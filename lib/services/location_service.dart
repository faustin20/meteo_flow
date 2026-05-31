import 'package:geolocator/geolocator.dart';

class LocationService {
  
  Future<Position?> getCurrentPosition() async {
    try {
      // Vérifier si le service GPS est activé
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print("❌ GPS non activé");
        return null;
      }

      // Vérifier la permission
      LocationPermission permission = await Geolocator.checkPermission();

      // Demander la permission si refusée
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      // Si toujours refusée, on redemande une dernière fois
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      // Si bloquée définitivement
      if (permission == LocationPermission.deniedForever) {
        print("❌ Permission bloquée définitivement");
        return null;
      }

      // Récupérer la position avec des paramètres plus forts
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,     // Meilleure précision
        timeLimit: const Duration(seconds: 15),
      );

      print("✅ Position GPS obtenue : ${position.latitude}, ${position.longitude}");
      return position;

    } catch (e) {
      print("❌ Erreur GPS : $e");
      return null;
    }
  }
}