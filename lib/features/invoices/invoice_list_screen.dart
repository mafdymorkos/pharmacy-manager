import 'package:flutter/material.dart';
import 'package:pharmacy_manager/core/widgets/app_scaffold.dart';
import 'package:pharmacy_manager/domain/invoices/invoice_type.dart';
import 'package:pharmacy_manager/features/invoices/main_invoice_screen.dart';

class InvoiceListScreen extends StatelessWidget {
  final String pharmacyId;
  final String? pharmacyName;
  const InvoiceListScreen({
    super.key,
    required this.pharmacyId,
    this.pharmacyName,
  });

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Invoices of $pharmacyName',
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => MainInvoiceScreen(
                          pharmacyId: pharmacyId,
                          type: InvoiceType.purchase,
                          pharmacyName: pharmacyName ?? '',
                        ),
                  ),
                );
              },
              child: const Text('New Purchase Invoice'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => MainInvoiceScreen(
                          pharmacyId: pharmacyId,
                          type: InvoiceType.sale,
                          pharmacyName: pharmacyName ?? '',
                        ),
                  ),
                );
              },
              child: const Text('New Sale Invoice'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => MainInvoiceScreen(
                          pharmacyId: pharmacyId,
                          type: InvoiceType.transfer,
                          pharmacyName: pharmacyName ?? '',
                        ),
                  ),
                );
              },
              child: const Text('New Transfer Invoice'),
            ),
            // const SizedBox(height: 12),
            // ElevatedButton(
            //   onPressed: () {
            //     Navigator.push(
            //       context,
            //       MaterialPageRoute(
            //         builder:
            //             (_) => MainInvoiceScreen(
            //               pharmacyId: pharmacyId,
            //               type: InvoiceType.returnInvoice,
            //               pharmacyName: pharmacyName ?? '',
            //             ),
            //       ),
            //     );
            //   },
            //   child: const Text('New Return Invoice'),
            // ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => MainInvoiceScreen(
                          pharmacyId: pharmacyId,
                          type: InvoiceType.adjustment,
                          pharmacyName: pharmacyName ?? '',
                        ),
                  ),
                );
              },
              child: const Text('New Adjustment Invoice'),
            ),
          ],
        ),
      ),
    );
  }
}
