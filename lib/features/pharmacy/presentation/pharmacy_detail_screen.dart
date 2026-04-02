import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/widgets/app_scaffold.dart';
import 'package:pharmacy_manager/core/widgets/states/app_state_widgets.dart';
import 'package:pharmacy_manager/features/invoices/invoice_list_screen.dart';
import 'package:pharmacy_manager/features/invoices/saved_invoices_screen.dart';
import 'package:pharmacy_manager/features/pharmacy/presentation/pharmacy_form_screen.dart';
import 'package:pharmacy_manager/features/products/product_list_screen.dart';
import 'package:pharmacy_manager/features/reports/reports_screen.dart';
import 'package:pharmacy_manager/features/stocktaking/stocktaking_history_screen.dart';
import 'package:pharmacy_manager/models/pharmacy_model.dart';
import 'package:pharmacy_manager/providers/pharmacy_provider.dart';

class PharmacyDetailScreen extends ConsumerStatefulWidget {
  final PharmacyModel pharmacy;

  const PharmacyDetailScreen({super.key, required this.pharmacy});

  @override
  ConsumerState<PharmacyDetailScreen> createState() =>
      _PharmacyDetailScreenState();
}

class _PharmacyDetailScreenState extends ConsumerState<PharmacyDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final pharmaciesAsync = ref.watch(pharmacyListProvider);

    return pharmaciesAsync.when(
      loading:
          () => const AppScaffold(
            title: 'Pharmacy Details',
            body: AppPageLoading(),
          ),
      error:
          (e, _) => AppScaffold(
            title: 'Pharmacy Details',
            body: AppPageError(error: e),
          ),
      data: (list) {
        final exists = list.any((p) => p.id == widget.pharmacy.id);

        if (!exists) {
          final navigatorContext = context;
          Future.microtask(() {
            // ignore: use_build_context_synchronously
            if (mounted) Navigator.pop(navigatorContext, true);
          });
          return const SizedBox();
        }

        final pharmacy = list.firstWhere((p) => p.id == widget.pharmacy.id);

        return AppScaffold(
          title: pharmacy.name,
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
                            (_) => ProductListScreen(
                              pharmacyId: pharmacy.id,
                              pharmacyName: pharmacy.name,
                            ),
                      ),
                    );
                  },
                  child: const Text('Products'),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => InvoiceListScreen(
                              pharmacyId: pharmacy.id,
                              pharmacyName: pharmacy.name,
                            ),
                      ),
                    );
                  },
                  child: const Text('Invoices'),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => SavedInvoicesScreen(
                              pharmacyId: pharmacy.id,
                              pharmacyName: pharmacy.name,
                            ),
                      ),
                    );
                  },
                  child: const Text('Invoices List'),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => StocktakingHistoryScreen(
                              pharmacyId: pharmacy.id,
                              pharmacyName: pharmacy.name,
                            ),
                      ),
                    );
                  },
                  child: const Text('Stocktaking'),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => ReportsScreen(
                              pharmacyId: pharmacy.id,
                              pharmacyName: pharmacy.name,
                            ),
                      ),
                    );
                  },
                  child: const Text('Reports'),
                ),
              ],
            ),
          ),
          floatingActionButton: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // ✏️ EDIT
              FloatingActionButton(
                heroTag: 'edit',
                mini: true,
                child: const Icon(Icons.edit),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) => PharmacyFormScreen(
                            isEdit: true,
                            pharmacy: pharmacy,
                          ),
                    ),
                  );
                },
              ),
              const SizedBox(width: 12),

              // ❌ DELETE
              FloatingActionButton(
                heroTag: 'delete',
                mini: true,
                backgroundColor: Colors.red,
                child: const Icon(Icons.delete),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder:
                        (_) => AlertDialog(
                          title: const Text('Delete Pharmacy'),
                          content: const Text('Are you sure?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text(
                                'Delete',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                  );

                  if (confirm != true) return;

                  final scaffoldContext = context;
                  final error = await ref
                      .read(pharmacyListProvider.notifier)
                      .deletePharmacy(pharmacy.id);

                  if (!mounted) return;

                  if (error != null) {
                    if (!mounted) return;
                    // ignore: use_build_context_synchronously
                    showAppErrorSnackBar(scaffoldContext, error);
                    return;
                  }

                  if (!mounted) return;
                  // ignore: use_build_context_synchronously
                  Navigator.pop(scaffoldContext, true);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
