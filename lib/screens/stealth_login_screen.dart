import 'package:flutter/material.dart';
import '../services/profile_service.dart';
import '../services/sos_service.dart';
import 'home_screen.dart';
import '../widgets/fake_calculator.dart';

class StealthLoginScreen extends StatefulWidget {
  const StealthLoginScreen({super.key});

  @override
  State<StealthLoginScreen> createState() => _StealthLoginScreenState();
}

class _StealthLoginScreenState extends State<StealthLoginScreen> {
  String _pin = '';
  String _errorMessage = '';
  bool _isVerifying = false;

  void _onNumberPressed(int number) {
    if (_pin.length < 4) {
      setState(() {
        _pin += number.toString();
        _errorMessage = '';
      });

      if (_pin.length == 4) {
        _verifyPin();
      }
    }
  }

  void _onBackspacePressed() {
    if (_pin.isNotEmpty) {
      setState(() {
        _pin = _pin.substring(0, _pin.length - 1);
        _errorMessage = '';
      });
    }
  }

  void _onClearPressed() {
    setState(() {
      _pin = '';
      _errorMessage = '';
    });
  }

  Future<void> _verifyPin() async {
    setState(() {
      _isVerifying = true;
    });

    // Short delay to let the user see the last digit filled
    await Future.delayed(const Duration(milliseconds: 150));

    final result = await ProfileService.validatePin(_pin);

    if (!mounted) return;

    if (result == 'normal') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else if (result == 'duress') {
      // SILENT SOS trigger - no UI notification to prevent detection by threat actor
      SOSService.sendSOS(context, silent: true);

      // Instantly open the fake calculator decoy screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const FakeCalculator()),
      );
    } else {
      setState(() {
        _pin = '';
        _errorMessage = 'Incorrect PIN. Try again.';
        _isVerifying = false;
      });
    }
  }

  Widget _buildPinDot(int index) {
    final isFilled = _pin.length > index;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isFilled
            ? Colors.blueAccent
            : Colors.white.withValues(alpha: 0.15),
        border: Border.all(
          color: isFilled ? Colors.blueAccent : Colors.white30,
          width: 1.5,
        ),
        boxShadow: isFilled
            ? [
                BoxShadow(
                  color: Colors.blueAccent.withValues(alpha: 0.5),
                  blurRadius: 8,
                  spreadRadius: 1,
                )
              ]
            : [],
      ),
    );
  }

  Widget _buildKeypadButton(String label, VoidCallback onPressed, {bool isIcon = false, IconData? icon}) {
    return Container(
      margin: const EdgeInsets.all(12),
      width: 75,
      height: 75,
      child: OutlinedButton(
        onPressed: _isVerifying ? null : onPressed,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Colors.white.withValues(alpha: 0.1), width: 1),
          shape: const CircleBorder(),
          backgroundColor: Colors.white.withValues(alpha: 0.03),
          foregroundColor: Colors.white,
          padding: EdgeInsets.zero,
        ),
        child: isIcon
            ? Icon(icon, size: 24, color: Colors.white70)
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w400,
                  fontFamily: 'Outfit',
                ),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0B0F19), // Premium dark background
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            // Security Lock Icon
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blueAccent.withValues(alpha: 0.1),
              ),
              child: const Icon(
                Icons.lock_outline,
                size: 40,
                color: Colors.blueAccent,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "Identity Verification",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Enter safety PIN to unlock RescueMesh",
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 40),
            // PIN Dots Indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) => _buildPinDot(index)),
            ),
            const SizedBox(height: 24),
            // Error Message
            SizedBox(
              height: 20,
              child: Text(
                _errorMessage,
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Spacer(),
            // Keypad
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildKeypadButton('1', () => _onNumberPressed(1)),
                      _buildKeypadButton('2', () => _onNumberPressed(2)),
                      _buildKeypadButton('3', () => _onNumberPressed(3)),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildKeypadButton('4', () => _onNumberPressed(4)),
                      _buildKeypadButton('5', () => _onNumberPressed(5)),
                      _buildKeypadButton('6', () => _onNumberPressed(6)),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildKeypadButton('7', () => _onNumberPressed(7)),
                      _buildKeypadButton('8', () => _onNumberPressed(8)),
                      _buildKeypadButton('9', () => _onNumberPressed(9)),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildKeypadButton('C', _onClearPressed, isIcon: true, icon: Icons.clear),
                      _buildKeypadButton('0', () => _onNumberPressed(0)),
                      _buildKeypadButton('⌫', _onBackspacePressed, isIcon: true, icon: Icons.backspace_outlined),
                    ],
                  ),
                ],
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
