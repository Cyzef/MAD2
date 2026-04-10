import 'package:flutter/material.dart';
import 'city_weather_screen.dart';

class CityListScreen extends StatelessWidget {
  const CityListScreen({Key? key}) : super(key: key);

  final List<String> cities = const [
    "Delhi",
    "Mumbai",
    "Pune",
    "Chennai",
    "Bangalore",
    "Kolkata",
    "Hyderabad"
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("City Weather List"),
        centerTitle: true,
      ),
      body: ListView.builder(
        itemCount: cities.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              title: Text(cities[index]),
              trailing: const Icon(Icons.arrow_forward),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        CityWeatherScreen(cityName: cities[index]),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
