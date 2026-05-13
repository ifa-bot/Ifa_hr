import 'package:flutter/material.dart';

class SplitScreen extends StatelessWidget {
  const SplitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("30 / 70 Layout")),
      body: LayoutBuilder(
        builder: (context, constraints) {
          double width = constraints.maxWidth;

          /// 🔥 Mobile fallback (important)
          if (width < 600) {
            return Column(
              children: const [
                Expanded(
                  child: Box(color: Colors.red, text: "Left (30%)"),
                ),
                Expanded(
                  child: Box(color: Colors.blue, text: "Right (70%)"),
                ),
              ],
            );
          }

          /// 🔥 Desktop / Tablet → 30% / 70%
          return Row(
            children: const [
              Expanded(
                flex: 3, // 30%
                child: Box(color: Colors.red, text: "30%"),
              ),
              Expanded(
                flex: 7, // 70%
                child: Box(color: Colors.blue, text: "70%"),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Reusable box
class Box extends StatelessWidget {
  final Color color;
  final String text;

  const Box({super.key, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 20),
        ),
      ),
    );
  }
}
