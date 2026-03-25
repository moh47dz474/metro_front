import 'package:flutter/material.dart';

class NfcEntryPage extends StatefulWidget {
  const NfcEntryPage({super.key});
  @override
  State<NfcEntryPage> createState() => _NfcEntryPageState();
}

class _NfcEntryPageState extends State<NfcEntryPage> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Enter with NFC')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: Tween(begin: 0.9, end: 1.05).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
              child: const Icon(Icons.nfc, size: 96),
            ),
            const SizedBox(height: 14),
            const Text('Hold your card near the reader', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text('Scanning…', style: TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }
}