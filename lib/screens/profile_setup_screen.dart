import 'package:flutter/material.dart';
import '../services/profile_service.dart';
import 'home_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() =>
      _ProfileSetupScreenState();
}

class _ProfileSetupScreenState
    extends State<ProfileSetupScreen> {
  final TextEditingController usernameController =
      TextEditingController();
  final TextEditingController normalPinController =
      TextEditingController();
  final TextEditingController duressPinController =
      TextEditingController();

  bool isSaving = false;

  @override
  void dispose() {
    usernameController.dispose();
    normalPinController.dispose();
    duressPinController.dispose();
    super.dispose();
  }

  Future<void> saveProfile() async {
    final username = usernameController.text.trim();
    final normalPin = normalPinController.text.trim();
    final duressPin = duressPinController.text.trim();

    if (username.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a username'),
        ),
      );
      return;
    }

    if (normalPin.length != 4 || int.tryParse(normalPin) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Normal PIN must be a 4-digit number'),
        ),
      );
      return;
    }

    if (duressPin.length != 4 || int.tryParse(duressPin) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Duress PIN must be a 4-digit number'),
        ),
      );
      return;
    }

    if (normalPin == duressPin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Normal PIN and Duress PIN must be different'),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      await ProfileService.createProfile(
        username,
        normalPin: normalPin,
        duressPin: duressPin,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        ),
      );
    } catch (e) {
      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF2F4F7),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              crossAxisAlignment:
                  CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                const Icon(
                  Icons.security,
                  size: 80,
                  color: Colors.blue,
                ),
                const SizedBox(height: 20),
                const Text(
                  "Welcome to RescueMesh",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  "Set your Rescue identity & safety PINs",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 30),
                TextField(
                  controller:
                      usernameController,
                  decoration:
                      const InputDecoration(
                    labelText: "Username",
                    border:
                        OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: normalPinController,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  maxLength: 4,
                  decoration: const InputDecoration(
                    labelText: "Normal PIN (4 digits)",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.lock),
                    counterText: "",
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: duressPinController,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  maxLength: 4,
                  decoration: const InputDecoration(
                    labelText: "Duress PIN (4 digits - Stealth)",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.enhanced_encryption),
                    counterText: "",
                    helperText: "Enter this PIN to silently trigger SOS and display decoy calculator UI.",
                    helperMaxLines: 2,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed:
                      isSaving ? null : saveProfile,
                  style:
                      ElevatedButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(
                      vertical: 16,
                    ),
                  ),
                  child: isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          "Continue",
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