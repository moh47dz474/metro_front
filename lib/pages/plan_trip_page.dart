import 'package:flutter/material.dart';

class PlanTripPage extends StatelessWidget {
  const PlanTripPage({super.key});
  @override
  Widget build(BuildContext context) => _placeholderScreen(context, 'Plan Trip');

  Widget _placeholderScreen(BuildContext context, String title) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text('$title screen coming soon!',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
      ),
    );
  }
}