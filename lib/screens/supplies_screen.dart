import 'package:flutter/material.dart';
import 'package:rescue_mesh/screens/message_screen.dart';

class SuppliesScreen extends StatefulWidget {
  const SuppliesScreen({super.key});

  @override
  State<SuppliesScreen> createState() => _SuppliesScreenState();
}

class _SuppliesScreenState extends State<SuppliesScreen> {
  List<String> selectedItems = [];
  String urgency = "Medium";

  List<Map<String, dynamic>> items = [
    {"name": "Water", "icon": Icons.water_drop},
    {"name": "Food", "icon": Icons.fastfood},
    {"name": "Medical", "icon": Icons.medical_services},
    {"name": "Blanket", "icon": Icons.bed},
    {"name": "Battery", "icon": Icons.battery_full},
    {"name": "Flashlight", "icon": Icons.flashlight_on},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF2F4F7),
      appBar: AppBar(
        title: const Text("Request Supplies"),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            // Title box
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withAlpha(51),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Icon(Icons.inventory, color: Colors.orange),
                  SizedBox(width: 10),
                  Expanded(child: Text("Request needed supplies nearby")),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Items Grid
            Expanded(
              child: GridView.builder(
                itemCount: items.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 2.5,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final isSelected = selectedItems.contains(item["name"]);

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          selectedItems.remove(item["name"]);
                        } else {
                          selectedItems.add(item["name"]);
                        }
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.orange : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(item["icon"],
                              color: isSelected ? Colors.white : Colors.black),
                          const SizedBox(width: 8),
                          Text(
                            item["name"],
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.black,
                            ),
                          )
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Urgency buttons
            Row(
              children: ["Low", "Medium", "High"].map((level) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: urgency == level
                            ? Colors.orange
                            : Colors.grey[300],
                      ),
                      onPressed: () {
                        setState(() {
                          urgency = level;
                        });
                      },
                      child: Text(level,
                          style: TextStyle(
                              color: urgency == level
                                  ? Colors.white
                                  : Colors.black)),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 10),

            // Send button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () {
  String message =
      "🚨 Supply Request\nItems: ${selectedItems.join(", ")}\nUrgency: $urgency";

  globalMessages.add(message);

 Navigator.pushAndRemoveUntil(
  context,
  MaterialPageRoute(
    builder: (context) => const MessageScreen(),
  ),
  (route) => false,
);
},
              child: const Text("Send Request"),
            )
          ],
        ),
      ),
    );
  }
}
