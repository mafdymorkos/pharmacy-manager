import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/widgets/buttons/custom_returned_add_floating_btn.dart';
import 'package:pharmacy_manager/core/widgets/states/app_state_widgets.dart';
import 'package:pharmacy_manager/features/pharmacy/presentation/pharmacy_form_screen.dart';
import 'package:pharmacy_manager/features/pharmacy/presentation/widgets/custom_pharmacy_list_card.dart';
import 'package:pharmacy_manager/providers/pharmacy_provider.dart';
import '../../../core/widgets/app_scaffold.dart';

class PharmacyListScreen extends ConsumerWidget {
  const PharmacyListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pharmacyState = ref.watch(pharmacyListProvider);

    return AppScaffold(
      isMainScreen: true,
      title: 'Pharmacies',
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: pharmacyState.when(
          loading: () => const AppPageLoading(),
          error:
              (e, _) => AppPageError(
                error: e,
                onRetry: () {
                  ref.read(pharmacyListProvider.notifier).loadPharmacies();
                },
              ),
          data: (pharmacies) {
            if (pharmacies.isEmpty) {
              return const AppEmptyState(
                icon: Icons.local_pharmacy_outlined,
                title: 'No pharmacies yet',
                subtitle: 'Start by adding your first pharmacy.',
              );
            }

            return GridView.builder(
              itemCount: pharmacies.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 3 / 2,
              ),
              itemBuilder: (context, index) {
                final pharmacy = pharmacies[index];
                return CustomPharmacyListCard(pharmacy: pharmacy);
              },
            );
          },
        ),
      ),

      floatingActionButton: CustomReturnedAddFlatingBTN(
        destination: (_) => const PharmacyFormScreen(),
        onReturn: () {
          ref.read(pharmacyListProvider.notifier).loadPharmacies();
        },
      ),
    );
  }
}
