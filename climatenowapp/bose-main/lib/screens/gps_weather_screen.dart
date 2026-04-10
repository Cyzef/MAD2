import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/weather_service.dart';

class GpsWeatherScreen extends StatefulWidget {
  const GpsWeatherScreen({Key? key}) : super(key: key);

  @override
  _GpsWeatherScreenState createState() => _GpsWeatherScreenState();
}

class _GpsWeatherScreenState extends State<GpsWeatherScreen> {
  bool isLoading = false;
  String? errorMessage;
  Map<String, dynamic>? weatherData;
  Position? currentPosition;

  Future<void> _getCurrentLocationWeather() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          errorMessage = "Location services are disabled. Please enable them.";
          isLoading = false;
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            errorMessage = "Location permission denied.";
            isLoading = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          errorMessage = "Location permissions are permanently denied.";
          isLoading = false;
        });
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      // Use lat/lon directly with the weather API — no geocoding needed
      Map<String, dynamic> weather = await WeatherService()
          .getWeatherByCoordinates(position.latitude, position.longitude);

      if (!mounted) return;

      setState(() {
        currentPosition = position;
        weatherData = weather;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = "Error: ${e.toString()}";
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("GPS Weather"),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.location_on, size: 80, color: Color(0xFF1E88E5)),
              const SizedBox(height: 20),
              const Text(
                "Get weather for your current location",
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: isLoading ? null : _getCurrentLocationWeather,
                icon: const Icon(Icons.my_location),
                label: const Text("Detect My Location"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E88E5),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
              const SizedBox(height: 30),
              if (isLoading) const CircularProgressIndicator(),
              if (errorMessage != null)
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(
                    errorMessage!,
                    style: const TextStyle(color: Colors.red, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ),
              if (weatherData != null)
                Card(
                  elevation: 5,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(
                          "${weatherData!['city']}",
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        if (currentPosition != null)
                          Text(
                            "Lat: ${currentPosition!.latitude.toStringAsFixed(2)}, "
                            "Lon: ${currentPosition!.longitude.toStringAsFixed(2)}",
                            style: const TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        const SizedBox(height: 15),
                        Text(
                          "${weatherData!['temp']}°C",
                          style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Color(0xFF1E88E5)),
                        ),
                        const SizedBox(height: 10),
                        Text("Humidity: ${weatherData!['humidity']}%", style: const TextStyle(fontSize: 16)),
                        const SizedBox(height: 5),
                        Text("${weatherData!['description']}", style: const TextStyle(fontSize: 16, color: Colors.grey)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
