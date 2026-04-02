import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/widgets/form_widgets/app_text_field.dart';
import 'package:pharmacy_manager/core/widgets/form_widgets/section_title.dart';
import 'package:pharmacy_manager/core/widgets/states/app_state_widgets.dart';
import 'package:pharmacy_manager/models/invoice_pharmacy_search_model.dart';
import 'package:pharmacy_manager/providers/invoice_provider.dart';
import 'package:pharmacy_manager/providers/search_pharmacy_provider.dart';

class TransferPharmacySection extends ConsumerWidget {
  final TextEditingController pharmacySearchController;
  final String pharmacyQuery;
  final PharmacySearchModel? selectedPharmacy;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<PharmacySearchModel> onPharmacySelected;

  const TransferPharmacySection({
    super.key,
    required this.pharmacySearchController,
    required this.pharmacyQuery,
    required this.selectedPharmacy,
    required this.onSearchChanged,
    required this.onPharmacySelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchAsync = ref.watch(searchPharmacyProvider(pharmacyQuery));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle("Transfer To Pharmacy"),
        AppTextField(
          label: "Search pharmacy",
          controller: pharmacySearchController,
          onChanged: onSearchChanged,
        ),
        searchAsync.when(
          data: (results) {
            if (results.isEmpty) return const SizedBox();

            return Container(
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: results.length,
                itemBuilder: (context, index) {
                  final pharmacy = results[index];

                  return ListTile(
                    title: Text(pharmacy.name),
                    onTap: () {
                      onPharmacySelected(pharmacy);
                      ref
                          .read(invoiceProvider.notifier)
                          .setToPharmacy(pharmacy.id);
                      FocusScope.of(context).unfocus();
                    },
                  );
                },
              ),
            );
          },
          loading:
              () => const Padding(
                padding: EdgeInsets.all(8),
                child: CircularProgressIndicator(),
              ),
          error: (e, _) => AppInlineError(error: e),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
