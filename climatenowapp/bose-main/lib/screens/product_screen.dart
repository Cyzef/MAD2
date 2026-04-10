import 'package:flutter/material.dart';

class Product {
  final String name;
  final String description;
  final double price;
  final IconData icon;
  final Color color;

  const Product({
    required this.name,
    required this.description,
    required this.price,
    required this.icon,
    required this.color,
  });
}

class ProductScreen extends StatefulWidget {
  const ProductScreen({Key? key}) : super(key: key);

  @override
  _ProductScreenState createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  bool isGridView = true;

  final List<Product> products = const [
    Product(
      name: "Weather Pro",
      description: "Advanced weather forecasting with hourly updates",
      price: 4.99,
      icon: Icons.wb_sunny,
      color: Colors.orange,
    ),
    Product(
      name: "Storm Tracker",
      description: "Real-time storm and hurricane tracking",
      price: 6.99,
      icon: Icons.thunderstorm,
      color: Colors.deepPurple,
    ),
    Product(
      name: "Rain Alert",
      description: "Get notified before it rains in your area",
      price: 2.99,
      icon: Icons.water_drop,
      color: Colors.blue,
    ),
    Product(
      name: "UV Monitor",
      description: "Track UV index and get sun safety tips",
      price: 3.49,
      icon: Icons.light_mode,
      color: Colors.amber,
    ),
    Product(
      name: "Wind Map",
      description: "Visualize wind patterns and speed globally",
      price: 5.49,
      icon: Icons.air,
      color: Colors.teal,
    ),
    Product(
      name: "Snow Watch",
      description: "Snowfall predictions and ski conditions",
      price: 3.99,
      icon: Icons.ac_unit,
      color: Colors.lightBlue,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Our Products"),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(isGridView ? Icons.list : Icons.grid_view),
            onPressed: () {
              setState(() {
                isGridView = !isGridView;
              });
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: isGridView ? _buildGridView() : _buildListView(),
      ),
    );
  }

  Widget _buildGridView() {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.85,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: product.color.withOpacity(0.2),
                  child: Icon(product.icon, size: 30, color: product.color),
                ),
                const SizedBox(height: 10),
                Text(
                  product.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 5),
                Text(
                  "\$${product.price.toStringAsFixed(2)}",
                  style: TextStyle(
                    color: product.color,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildListView() {
    return ListView.builder(
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return Card(
          elevation: 3,
          margin: const EdgeInsets.symmetric(vertical: 5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: CircleAvatar(
              radius: 25,
              backgroundColor: product.color.withOpacity(0.2),
              child: Icon(product.icon, color: product.color),
            ),
            title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(product.description),
            trailing: Text(
              "\$${product.price.toStringAsFixed(2)}",
              style: TextStyle(
                color: product.color,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        );
      },
    );
  }
}
