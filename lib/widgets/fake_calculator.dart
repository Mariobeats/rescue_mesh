import 'package:flutter/material.dart';
import '../screens/home_screen.dart';
import '../services/profile_service.dart';

class FakeCalculator extends StatefulWidget {
  const FakeCalculator({super.key});

  @override
  State<FakeCalculator> createState() => _FakeCalculatorState();
}

class _FakeCalculatorState extends State<FakeCalculator> {
  String _display = '';
  String _subDisplay = '';
  double? _firstOperand;
  String? _operator;
  bool _shouldResetDisplay = false;

  void _onPressed(String value) {
    setState(() {
      if (value == 'C') {
        _display = '';
        _subDisplay = '';
        _firstOperand = null;
        _operator = null;
      } else if (value == '=') {
        _evaluate();
      } else if (['+', '-', '*', '/'].contains(value)) {
        if (_display.isNotEmpty) {
          _firstOperand = double.tryParse(_display);
          _operator = value;
          _subDisplay = '$_display $value';
          _shouldResetDisplay = true;
        }
      } else {
        if (_shouldResetDisplay) {
          _display = value;
          _shouldResetDisplay = false;
        } else {
          _display += value;
        }
      }
    });
  }

  Future<void> _evaluate() async {
    // Hidden Backdoor Exit check: If the user inputs their normal PIN and presses '=',
    // it will exit the fake decoy calculator and navigate to the real HomeScreen.
    final normalPin = (await ProfileService.getProfile()).normalPin;
    if (_display == normalPin) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
      return;
    }

    if (_firstOperand == null || _operator == null || _display.isEmpty) return;

    final secondOperand = double.tryParse(_display);
    if (secondOperand == null) return;

    double result = 0;
    switch (_operator) {
      case '+':
        result = _firstOperand! + secondOperand;
        break;
      case '-':
        result = _firstOperand! - secondOperand;
        break;
      case '*':
        result = _firstOperand! * secondOperand;
        break;
      case '/':
        result = secondOperand == 0 ? 0 : _firstOperand! / secondOperand;
        break;
    }

    String resultStr = result.toString();
    if (resultStr.endsWith('.0')) {
      resultStr = resultStr.substring(0, resultStr.length - 2);
    }

    _subDisplay = '$_firstOperand $_operator $secondOperand =';
    _display = resultStr;
    _firstOperand = null;
    _operator = null;
  }

  Widget _buildButton(String text, {Color? color, Color? textColor}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ElevatedButton(
          onPressed: () => _onPressed(text),
          style: ElevatedButton.styleFrom(
            backgroundColor: color ?? const Color(0xff2A2D36),
            foregroundColor: textColor ?? Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 4,
          ),
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff17181A),
      body: SafeArea(
        child: Column(
          children: [
            // Display Area
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                alignment: Alignment.bottomRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _subDisplay,
                      style: const TextStyle(
                        color: Color(0xff555555),
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Text(
                        _display.isEmpty ? '0' : _display,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 64,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Keyboard Area
            Container(
              padding: const EdgeInsets.all(8.0),
              decoration: const BoxDecoration(
                color: Color(0xff22242B),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildButton('C', color: const Color(0xff4B5EFC), textColor: Colors.white),
                      _buildButton('/', color: const Color(0xff2A2D36), textColor: const Color(0xff4B5EFC)),
                      _buildButton('*', color: const Color(0xff2A2D36), textColor: const Color(0xff4B5EFC)),
                      _buildButton('-', color: const Color(0xff2A2D36), textColor: const Color(0xff4B5EFC)),
                    ],
                  ),
                  Row(
                    children: [
                      _buildButton('7'),
                      _buildButton('8'),
                      _buildButton('9'),
                      _buildButton('+', color: const Color(0xff2A2D36), textColor: const Color(0xff4B5EFC)),
                    ],
                  ),
                  Row(
                    children: [
                      _buildButton('4'),
                      _buildButton('5'),
                      _buildButton('6'),
                      _buildButton('=', color: const Color(0xff4B5EFC), textColor: Colors.white),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Row(
                          children: [
                            _buildButton('1'),
                            _buildButton('2'),
                            _buildButton('3'),
                          ],
                        ),
                      ),
                      _buildButton('0'),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
