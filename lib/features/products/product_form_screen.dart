import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/widgets/form_widgets/app_text_field.dart';
import 'package:pharmacy_manager/core/widgets/form_widgets/danger_button.dart';
import 'package:pharmacy_manager/core/widgets/form_widgets/primary_button.dart';
import 'package:pharmacy_manager/core/widgets/form_widgets/section_title.dart';
import 'package:pharmacy_manager/core/widgets/states/app_state_widgets.dart';
import 'package:pharmacy_manager/models/product_model.dart';
import 'package:pharmacy_manager/providers/product_provider.dart';
import '../../core/widgets/app_scaffold.dart';

class ProductFormScreen extends ConsumerStatefulWidget {
  final ProductModel? product;
  final String pharmacyId;

  const ProductFormScreen({super.key, this.product, required this.pharmacyId});

  bool get isEdit => product != null;

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _company;
  late final TextEditingController _sellPrice;
  late final TextEditingController _reorder;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();

    _name = TextEditingController();
    _company = TextEditingController();
    _sellPrice = TextEditingController();
    _reorder = TextEditingController();
    _notes = TextEditingController();

    final p = widget.product;

    if (p != null) {
      _name.text = p.name;
      _company.text = p.company ?? '';
      _sellPrice.text = p.sellPrice.toString();
      _reorder.text = p.reorderLevel.toString();
      _notes.text = p.notes ?? '';
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _company.dispose();
    _sellPrice.dispose();
    _reorder.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: widget.isEdit ? 'Edit Product' : 'Add Product',
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SectionTitle('Basic Info'),
            AppTextField(
              label: 'Product Name',
              controller: _name,
              required: true,
            ),
            AppTextField(
              label: 'Company',
              controller: _company,
              required: true,
            ),

            const SectionTitle('Pricing & Stock'),
            AppTextField(
              label: 'Sell Price',
              controller: _sellPrice,
              required: true,
              keyboardType: TextInputType.number,
            ),
            AppTextField(
              label: 'Reorder Level',
              controller: _reorder,
              required: true,
              keyboardType: TextInputType.number,
            ),

            const SectionTitle('Notes'),
            AppTextField(label: 'Notes', controller: _notes, maxLines: 3),

            const SizedBox(height: 24),
            PrimaryButton(
              text: widget.isEdit ? 'Update Product' : 'Save Product',
              onPressed: _onSave,
            ),

            if (widget.isEdit)
              DangerButton(text: 'Delete Product', onPressed: _onDelete),
          ],
        ),
      ),
    );
  }

  void _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    final sellPrice = double.tryParse(_sellPrice.text.trim());
    final reorderLevel = int.tryParse(_reorder.text.trim());

    if (sellPrice == null || reorderLevel == null) {
      if (!mounted) return;
      showAppErrorSnackBar(context, 'Enter valid numeric values');
      return;
    }

    final product = ProductModel(
      id: widget.product?.id ?? '',
      name: _name.text.trim(),
      company: _company.text.trim().isEmpty ? null : _company.text.trim(),
      sellPrice: sellPrice,
      reorderLevel: reorderLevel,
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      createdAt: widget.product?.createdAt ?? DateTime.now(),
    );

    final notifier = ref.read(
      productListByPharmacyProvider(widget.pharmacyId).notifier,
    );

    String? error;

    if (widget.isEdit) {
      error = await notifier.updateProduct(product);
    } else {
      error = await notifier.addProduct(product);
    }

    if (error != null) {
      if (!mounted) return;
      showAppErrorSnackBar(context, error);
      return;
    }

    if (mounted) Navigator.pop(context, true);
  }

  void _onDelete() async {
    if (widget.product == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text('Delete Product'),
            content: const Text(
              'Are you sure you want to delete this product?',
            ),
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

    final notifier = ref.read(
      productListByPharmacyProvider(widget.pharmacyId).notifier,
    );

    final error = await notifier.deleteProduct(widget.product!.id);

    if (!mounted) return;

    if (error != null) {
      showAppErrorSnackBar(context, error);
      return;
    }

    Navigator.pop(context, true);
  }
}
