import 'package:flutter/material.dart';

class InvoiceHeaderSection extends StatelessWidget {
  final String? pharmacyName;

  const InvoiceHeaderSection({
    super.key,
    required this.pharmacyName,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        pharmacyName ?? '',
        style: const TextStyle(
          fontSize: 25,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}