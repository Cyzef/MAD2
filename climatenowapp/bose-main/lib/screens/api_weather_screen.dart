import 'package:flutter/material.dart';
import '../services/weather_service.dart';

class ApiWeatherScreen extends StatefulWidget {
  const ApiWeatherScreen({Key? key}) : super(key: key);

  @override
  _ApiWeatherScreenState createState() => _ApiWeatherScreenState();
}

class _ApiWeatherScreenState extends State<ApiWeatherScreen> {
  final TextEditingController cityController = TextEditingController();
  Future<Map<String, dynamic>>? weatherFuture;

  void fetchWeather() {
    if (cityController.text.trim().isEmpty) return;
    setState(() {
      weatherFuture = WeatherService().getWeather(cityController.text.trim());
    });
  }

  @override
  void dispose() {
    cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Search Weather"),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: cityController,
              decoration: InputDecoration(
                labelText: "Enter City",
                prefixIcon: const Icon(Icons.location_city),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: fetchWeather,
                ),
              ),
              onSubmitted: (_) => fetchWeather(),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: fetchWeather,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E88E5),
                foregroundColor: Colors.white,
              ),
              child: const Text("Get Weather"),
            ),
            const SizedBox(height: 20),
            weatherFuture == null
                ? const Text("Enter city to get weather")
                : FutureBuilder<Map<String, dynamic>>(
                    future: weatherFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const CircularProgressIndicator();
                      } else if (snapshot.hasError) {
                        return const Text("Error fetching data. Check city name.");
                      } else if (snapshot.hasData) {
                        var data = snapshot.data!;
                        return Card(
                          elevation: 5,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              children: [
                                Text(
                                  "${data['temp']}°C",
                                  style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Color(0xFF1E88E5)),
                                ),
                                const SizedBox(height: 10),
                                Text("Humidity: ${data['humidity']}%", style: const TextStyle(fontSize: 16)),
                                const SizedBox(height: 5),
                                Text("${data['description']}", style: const TextStyle(fontSize: 16, color: Colors.grey)),
                              ],
                            ),
                          ),
                        );
                      } else {
                        return const Text("No data available");
                      }
                    },
                  )
          ],
        ),
      ),
    );
  }
}
