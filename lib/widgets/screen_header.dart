import 'package:flutter/material.dart';
import 'package:metro/theme/app_colors.dart';

class ScreenHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  const ScreenHeader({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(.1)),
          ),
          padding: const EdgeInsets.all(10),
          child: Image.asset('assets/logoMetro.png', height: 36, fit: BoxFit.contain),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(subtitle,
                  style: const TextStyle(color: AppColors.onDarkSubtle, fontSize: 13)),
              const SizedBox(height: 4),
              Text(title,
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -.2)),
            ],
          ),
        ),
      ],
    );
  }
}