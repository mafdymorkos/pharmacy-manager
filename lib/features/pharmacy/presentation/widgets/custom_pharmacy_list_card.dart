import 'package:flutter/material.dart';
import 'package:pharmacy_manager/features/pharmacy/presentation/pharmacy_detail_screen.dart';
import 'package:pharmacy_manager/models/pharmacy_model.dart';

class CustomPharmacyListCard extends StatelessWidget {
  final PharmacyModel pharmacy;

  const CustomPharmacyListCard({super.key, required this.pharmacy});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (_) => PharmacyDetailScreen(
                    pharmacy: pharmacy,
                  ),
            ),
          );
        },
        child: Center(
          child: Text(
            pharmacy.name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
      ),
    );
  }
}
