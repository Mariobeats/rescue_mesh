import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_sms/flutter_sms.dart';
import 'add_contact_screen.dart';
import 'contact_list_screen.dart';
import 'package:geolocator/geolocator.dart';

class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> with SingleTickerProviderStateMixin {
  bool isPressed = false;
  bool _sosTriggered = false;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ✅ HOLD FUNCTION
  Future<void> _handleSosHold() async {
    if (_sosTriggered) return;

    await Future.delayed(const Duration(milliseconds: 1800));

    if (!mounted || !isPressed || _sosTriggered) return;

    setState(() => _sosTriggered = true);

    try {
      await sendSOS();
    } catch (e) {
      debugPrint("SOS Error: $e");
    }

    if (!mounted) return;

    _controller.stop();
    _controller.reset();

    setState(() => isPressed = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("SOS Alert Sent Successfully 🚨"),
        duration: Duration(seconds: 2),
      ),
    );
  }

  // ✅ SEND SOS SMS
  Future<void> sendSOS() async {
    final prefs = await SharedPreferences.getInstance();
    final contacts = prefs.getStringList('contacts') ?? [];

    if (!mounted) return;

    if (contacts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No contacts saved")),
      );
      return;
    }

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please turn on location services")),
        );
        return;
      }

      // 🔥 LOCATION PERMISSION CHECK
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Location permission denied")),
        );
        return;
      }

      // 📍 GET CURRENT LOCATION
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final locationUrl =
          "https://maps.google.com/?q=${position.latitude},${position.longitude}";
      final message =
          "SOS HELP!\nI am in danger.\nMy location: $locationUrl";

      final validContacts = contacts
          .where((c) => c.trim().isNotEmpty)
          .map((c) => c.trim())
          .toList();

      if (validContacts.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No valid contacts found")),
        );
        return;
      }

      await sendSMS(
        message: message,
        recipients: validContacts,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("SOS with location sent")),
      );
    } catch (e) {
      debugPrint("Failed to send SOS: $e");

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to send SOS")),
      );
    }
  }

  // ✅ UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF2F4F7),
      appBar: AppBar(
        title: const Text("SOS Emergency"),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddContactScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.list),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ContactListScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(Icons.warning, color: Colors.red, size: 40),
                const SizedBox(height: 10),
                const Text(
                  "Emergency Alert",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Press and hold for 2 seconds to send SOS",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 40),

                // 🔴 SOS BUTTON
                GestureDetector(
                  onTapDown: (_) {
                    setState(() {
                      isPressed = true;
                      _sosTriggered = false;
                    });
                    _controller.reset();
                    _controller.forward();
                    _handleSosHold();
                  },
                  onTapUp: (_) {
                    setState(() => isPressed = false);
                    _controller.reset();
                  },
                  onTapCancel: () {
                    setState(() => isPressed = false);
                    _controller.reset();
                  },
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        height: 200,
                        width: 200,
                        child: AnimatedBuilder(
                          animation: _controller,
                          builder: (context, child) {
                            return CircularProgressIndicator(
                              strokeWidth: 6,
                              color: Colors.red,
                              backgroundColor: Colors.red.withValues(alpha: 0.2),
                            );
                          },
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        curve: Curves.easeInOut,
                        height: 160,
                        width: 160,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red.withValues(alpha: 0.6),
                              blurRadius: isPressed ? 30 : 12,
                              spreadRadius: isPressed ? 6 : 2,
                            )
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            "SOS\nHold",
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white, fontSize: 18),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
