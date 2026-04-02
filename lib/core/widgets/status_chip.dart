import 'package:flutter/material.dart';

class StatusChip extends StatelessWidget {
  final String text;
  final bool warning;

  const StatusChip({
    super.key,
    required this.text,
    this.warning = false,
  });

  @override
  Widget build(BuildContext context) {
    return Chip(
      backgroundColor: warning ? Colors.red[100] : Colors.green[100],
      label: Text(
        text,
        style: TextStyle(
          color: warning ? Colors.red : Colors.green,
        ),
      ),
    );
  }
}
