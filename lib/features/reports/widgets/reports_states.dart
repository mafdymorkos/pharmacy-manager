import 'package:flutter/material.dart';
import 'package:pharmacy_manager/core/widgets/info_card.dart';

class ReportsLoadingCard extends StatelessWidget {
  const ReportsLoadingCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const InfoCard(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 22),
        child: Center(
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }
}

class ReportsErrorCard extends StatelessWidget {
  final String message;

  const ReportsErrorCard({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded, color: Colors.red),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

class ReportsEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const ReportsEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 26, color: Colors.grey),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.grey[700],
            fontSize: 12.5,
          ),
        ),
      ],
    );
  }
}