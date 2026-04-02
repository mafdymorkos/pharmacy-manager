import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/widgets/form_widgets/app_text_field.dart';
import 'package:pharmacy_manager/core/widgets/form_widgets/danger_button.dart';
import 'package:pharmacy_manager/core/widgets/form_widgets/primary_button.dart';
import 'package:pharmacy_manager/core/widgets/states/app_state_widgets.dart';
import 'package:pharmacy_manager/models/pharmacy_model.dart';
import 'package:pharmacy_manager/providers/pharmacy_provider.dart';
import '../../../core/widgets/app_scaffold.dart';

class PharmacyFormScreen extends ConsumerStatefulWidget {
  final bool isEdit;
  final PharmacyModel? pharmacy;

  const PharmacyFormScreen({super.key, this.isEdit = false, this.pharmacy});

  @override
  ConsumerState<PharmacyFormScreen> createState() => _PharmacyFormScreenState();
}

class _PharmacyFormScreenState extends ConsumerState<PharmacyFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _address;
  late final TextEditingController _phone;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController();
    _address = TextEditingController();
    _phone = TextEditingController();

    if (widget.isEdit && widget.pharmacy != null) {
      _name.text = widget.pharmacy!.name;
      _address.text = widget.pharmacy!.address ?? '';
      _phone.text = widget.pharmacy!.phone ?? '';
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: widget.isEdit ? 'Edit pharmacy' : 'Add Phamacy',
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppTextField(
              label: 'Pharmacy Name',
              controller: _name,
              required: true,
            ),
            AppTextField(
              label: 'Address',
              controller: _address,
              required: false,
            ),
            AppTextField(
              label: 'Phone',
              controller: _phone,
              required: false,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              text: widget.isEdit ? 'Update Pharmacy' : 'Save Pharmacy',
              onPressed: _onSave,
            ),

            if (widget.isEdit)
              DangerButton(text: 'Delete Pharmacy', onPressed: _onDelete),
          ],
        ),
      ),
    );
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    String? error;

    if (widget.isEdit) {
      final updated = PharmacyModel(
        id: widget.pharmacy!.id,
        name: _name.text.trim(),
        address: _address.text.trim(),
        phone: _phone.text.trim(),
        createdAt: widget.pharmacy!.createdAt,
      );

      error = await ref
          .read(pharmacyListProvider.notifier)
          .updatePharmacy(updated);
    } else {
      final newPharmacy = PharmacyModel(
        id: '',
        name: _name.text.trim(),
        address: _address.text.trim(),
        phone: _phone.text.trim(),
        createdAt: DateTime.now(),
      );

      error = await ref
          .read(pharmacyListProvider.notifier)
          .addPharmacy(newPharmacy);
    }

    if (!mounted) return;

    if (error != null) {
      showAppErrorSnackBar(context, error);
      return;
    }

    Navigator.pop(context, true);
  }

  Future<void> _onDelete() async {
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
                child: const Text('Delete'),
              ),
            ],
          ),
    );

    if (confirm != true) return;

    final error = await ref
        .read(pharmacyListProvider.notifier)
        .deletePharmacy(widget.pharmacy!.id);

    if (!mounted) return;

    if (error != null) {
      showAppErrorSnackBar(context, error);
      return;
    }

    Navigator.pop(context, true);
  }
}
