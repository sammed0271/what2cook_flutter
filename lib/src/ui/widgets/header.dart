import 'package:flutter/material.dart';

class LogoWithSubtitle extends StatelessWidget {
  final String subtitle;

  const LogoWithSubtitle({super.key, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 110,
          height: 110,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFFF6B35),
          ),
          child: const Icon(
            Icons.restaurant_menu,
            color: Colors.white,
            size: 56,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'What2Cook',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: const Color(0xFFEA5B2B),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
