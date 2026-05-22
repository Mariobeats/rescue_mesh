import 'package:flutter/material.dart';

class LocationScreen extends StatelessWidget {
  const LocationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF2F4F7),
      appBar: AppBar(
        title: const Text("Share Location"),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [

          // Top Map UI (dummy)
          Container(
            height: 180,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.teal, Colors.greenAccent],
              ),
            ),
            child: const Center(
              child: Icon(Icons.location_on, size: 50, color: Colors.white),
            ),
          ),

          const SizedBox(height: 20),

          // Location Card
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Current Location",
                    style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 5),
                Text("Latitude: 23.2599° N"),
                Text("Longitude: 77.4126° E"),
                SizedBox(height: 5),
                Text("±15m accuracy",
                    style: TextStyle(color: Colors.green)),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Share Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Location Shared 📍")),
                );
              },
              icon: const Icon(Icons.share),
              label: const Text("Share My Location"),
            ),
          ),

          const SizedBox(height: 20),

          // Info Box
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.teal.withAlpha(128),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              "Your location will be visible to nearby RescueMesh users.",
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
