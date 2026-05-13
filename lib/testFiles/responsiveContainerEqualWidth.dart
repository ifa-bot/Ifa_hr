import 'package:flutter/material.dart';

class ResponsiveContainerScreen extends StatelessWidget {
  const ResponsiveContainerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("GridView Responsive")),
      body: GridView.count(
        padding: const EdgeInsets.all(16),

        /// 🔥 Always 2 equal containers
        crossAxisCount: 2,

        /// spacing
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,

        /// 🔥 important: control height properly
        childAspectRatio: 2, // increase/decrease based on height you want

        children: const [
          MyBox(color: Colors.red, text: "Container 1"),
          MyBox(color: Colors.blue, text: "Container 2"),
        ],
      ),
    );
  }
}

class MyBox extends StatelessWidget {
  final Color color;
  final String text;

  const MyBox({super.key, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 18),
        ),
      ),
    );
  }
}
