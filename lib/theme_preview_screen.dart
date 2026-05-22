import 'package:flutter/material.dart';

class ThemePreviewScreen extends StatelessWidget {
  const ThemePreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("RescueMesh Premium UI"),
      ),
      body: Center(
        child: Text(
          "Theme Preview Working",
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
    );
  }
}
