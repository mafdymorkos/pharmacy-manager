import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/core/errors/error_mapper.dart';
import 'package:pharmacy_manager/core/widgets/app_scaffold.dart';
import 'package:pharmacy_manager/domain/invoices/complete_invoice_request.dart';
import 'package:pharmacy_manager/domain/invoices/invoice_state.dart';
import 'package:pharmacy_manager/features/invoices/widgets/invoice_items_list.dart';
import 'package:pharmacy_manager/features/invoices/widgets/invoice_header_section.dart';
import 'package:pharmacy_manager/features/invoices/widgets/invoice_product_form_section.dart';
import 'package:pharmacy_manager/features/invoices/widgets/invoice_summary_bar.dart';
import 'package:pharmacy_manager/features/invoices/widgets/transfer_pharmacy_section.dart';
import 'package:pharmacy_manager/models/invoice_item_model.dart';
import 'package:pharmacy_manager/models/invoice_pharmacy_search_model.dart';
import 'package:pharmacy_manager/models/invoice_product_search_model.dart';
import 'package:pharmacy_manager/providers/complete_invoice_provider.dart';
import 'package:pharmacy_manager/providers/invoice_provider.dart';
import 'package:pharmacy_manager/providers/invoice_refresh_helper.dart';

import '../../core/widgets/form_widgets/app_text_field.dart';
import '../../core/widgets/form_widgets/section_title.dart';

import '../../domain/invoices/invoice_type.dart';

class MainInvoiceScreen extends ConsumerStatefulWidget {
  final String pharmacyId;
  final InvoiceType type;
  final String? pharmacyName;

  const MainInvoiceScreen({
    super.key,
    required this.pharmacyId,
    required this.type,
    this.pharmacyName,
  });

  @override
  ConsumerState<MainInvoiceScreen> createState() => _MainInvoiceScreenState();
}

class _MainInvoiceScreenState extends ConsumerState<MainInvoiceScreen> {
  InvoiceProductSearchModel? selectedProduct;
  DateTime? selectedExpiry;
  final formKey = GlobalKey<FormState>();

  final notesController = TextEditingController();
  final searchController = TextEditingController();
  final qtyController = TextEditingController();
  final costController = TextEditingController();
  final sellController = TextEditingController();
  final expDateController = TextEditingController();
  PharmacySearchModel? selectedPharmacy;
  final pharmacySearchController = TextEditingController();
  String pharmacyQuery = "";
  String query = "";
  Timer? _debounce;
  bool? isAdjustmentIncrease;
  String? selectedBatchId;
  ProviderSubscription<InvoiceState>? _invoiceListener;
  double? defaultProductPrice;

  bool get isSale => widget.type == InvoiceType.sale;
  bool get isPurchase => widget.type == InvoiceType.purchase;
  bool get isReturn => widget.type == InvoiceType.returnInvoice;
  bool get isTransfer => widget.type == InvoiceType.transfer;
  bool get isAdjustment => widget.type == InvoiceType.adjustment;

  bool get showSellPrice => isSale;
  bool get showCostPrice =>
      isPurchase || (isAdjustment && isAdjustmentIncrease == true);

  bool get showExpiry =>
      isPurchase || (isAdjustment && isAdjustmentIncrease == true);

  bool get needsAdjustmentDirection => isAdjustment;
  bool get isAdjustmentOut => isAdjustment && isAdjustmentIncrease == false;
  bool get isAdjustmentIn => isAdjustment && isAdjustmentIncrease == true;

  void _onPharmacySearchChanged(String value) {
    if (_debounce?.isActive ?? false) {
      _debounce!.cancel();
    }

    _debounce = Timer(const Duration(milliseconds: 400), () {
      setState(() {
        pharmacyQuery = value;
      });
    });
  }

  InvoiceItem? _buildPurchaseItem() {
    if (selectedProduct == null) {
      _showError("Select product");
      return null;
    }

    final qty = int.tryParse(qtyController.text) ?? 0;
    final cost = double.tryParse(costController.text);
    final expiry = selectedExpiry;

    final item = InvoiceItem(
      productId: selectedProduct!.id,
      productName: selectedProduct!.name,
      quantity: qty,
      costPrice: cost,
      expiry: expiry,
    );

    final notifier = ref.read(invoiceProvider.notifier);
    final error = notifier.validatePurchase(item);

    if (error != null) {
      _showError(error);
      return null;
    }

    return item;
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _resetForm() {
    setState(() {
      selectedProduct = null;
      selectedExpiry = null;
      selectedBatchId = null;
      query = "";
      if (isAdjustment) {
        isAdjustmentIncrease = null;
      }
    });

    searchController.clear();
    qtyController.clear();
    sellController.clear();
    costController.clear();
    expDateController.clear();
  }

  @override
  void initState() {
    super.initState();

    _invoiceListener = ref.listenManual<InvoiceState>(invoiceProvider, (
      prev,
      next,
    ) {
      final editing = next.editingItem;

      if (editing != null && mounted) {
        qtyController.text = editing.quantity.toString();
        costController.text = editing.costPrice?.toString() ?? '';
        sellController.text = editing.sellPrice?.toString() ?? '';

        selectedProduct = InvoiceProductSearchModel(
          id: editing.productId,
          name: editing.productName,
          sellPrice: editing.sellPrice ?? 0,
          availableQty: 0,
          company: editing.company ?? "",
          pausedQty: 0,
          expiredQty: 0,
        );

        selectedExpiry = editing.expiry;
        expDateController.text =
            editing.expiry != null
                ? "${editing.expiry!.day}/${editing.expiry!.month}/${editing.expiry!.year}"
                : "";

        if (widget.type == InvoiceType.adjustment) {
          isAdjustmentIncrease = editing.isIncrease;
        }

        if (widget.type == InvoiceType.transfer) {
          // مفيش حاجة إضافية هنا دلوقتي
        }

        setState(() {});
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(invoiceProvider.notifier);

      notifier.clear();
      notifier.setFromPharmacy(widget.pharmacyId);
      notifier.setType(widget.type);
    });
  }

  Future<void> _pickExpiryDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2500),
    );

    if (picked != null) {
      setState(() {
        selectedExpiry = picked;
        expDateController.text = "${picked.day}/${picked.month}/${picked.year}";
      });
    }
  }

  @override
  void dispose() {
    _invoiceListener?.close();
    _debounce?.cancel();
    notesController.dispose();
    searchController.dispose();
    qtyController.dispose();
    costController.dispose();
    sellController.dispose();
    expDateController.dispose();
    pharmacySearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = _getTitle();
    final state = ref.watch(invoiceProvider);
    final isEditing = state.editingItem != null;

    if (isReturn) {
      return const AppScaffold(
        title: 'Return Invoice',
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Returns must be created from a saved sale invoice item.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return AppScaffold(
      title: title,
      bottomNavigationBar: InvoiceSummaryBar(
        onSave: _saveInvoice,
        type: widget.type,
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          children: [
            InvoiceHeaderSection(pharmacyName: widget.pharmacyName),

            if (isTransfer)
              TransferPharmacySection(
                pharmacySearchController: pharmacySearchController,
                pharmacyQuery: pharmacyQuery,
                selectedPharmacy: selectedPharmacy,
                onSearchChanged: _onPharmacySearchChanged,
                onPharmacySelected: (pharmacy) {
                  setState(() {
                    selectedPharmacy = pharmacy;
                    pharmacySearchController.text = pharmacy.name;
                    pharmacyQuery = "";
                  });
                },
              ),

            InvoiceProductFormSection(
              type: widget.type,
              pharmacyId: widget.pharmacyId,
              selectedProduct: selectedProduct,
              selectedExpiry: selectedExpiry,
              selectedBatchId: selectedBatchId,
              isAdjustmentIncrease: isAdjustmentIncrease,
              isEditing: isEditing,
              searchController: searchController,
              qtyController: qtyController,
              costController: costController,
              sellController: sellController,
              expDateController: expDateController,
              onProductSelected: (product) {
                setState(() {
                  selectedProduct = product;
                  selectedBatchId = null;
                  searchController.text = product.name;

                  if (isSale) {
                    defaultProductPrice = product.sellPrice;
                    sellController.text = product.sellPrice.toString();
                  }
                });
              },
              onAdjustmentTypeChanged: (value) {
                setState(() {
                  isAdjustmentIncrease = value;
                  selectedBatchId = null;
                  qtyController.clear();
                  costController.clear();
                  expDateController.clear();
                  selectedExpiry = null;
                });
              },
              onBatchChanged: (value) {
                setState(() {
                  selectedBatchId = value;
                });
              },
              onPickExpiryDate: _pickExpiryDate,
              onAddItemPressed: _handleAddItem,
            ),

            const SizedBox(height: 24),

            InvoiceItemsList(
              type: widget.type,
              items: state.items,
              defaultSellPrice:
                  widget.type == InvoiceType.sale ? defaultProductPrice : null,
            ),

            const SizedBox(height: 24),

            const SectionTitle("Notes"),
            AppTextField(
              label: "Notes",
              controller: notesController,
              maxLines: 3,
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  String _getTitle() {
    switch (widget.type) {
      case InvoiceType.purchase:
        return "Purchase Invoice  شراء";

      case InvoiceType.sale:
        return "Sale Invoice  بيع";

      case InvoiceType.transfer:
        return "Transfer Invoice  تحويل";

      case InvoiceType.returnInvoice:
        return "Return Invoice  مرتجع";

      case InvoiceType.adjustment:
        return "Stock Adjustment  تسوية";
    }
  }

  Future<void> _handleAddItem() async {
    final notifier = ref.read(invoiceProvider.notifier);
    final state = ref.read(invoiceProvider);

    if (selectedProduct == null) {
      _showError("Select product");
      return;
    }

    final qty = int.tryParse(qtyController.text) ?? 0;
    if (qty <= 0) {
      _showError("Enter valid quantity");
      return;
    }

    if (isTransfer && selectedPharmacy == null) {
      _showError("Select transfer pharmacy");
      return;
    }

    if (isSale) {
      final sell = double.tryParse(sellController.text);
      if (sell == null || sell <= 0) {
        _showError("Enter valid sell price");
        return;
      }

      final error = await notifier.addProduct(
        productId: selectedProduct!.id,
        productName: selectedProduct!.name,
        qty: qty,
        sellPrice: sell,
      );

      if (error != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: Colors.red),
        );
        return;
      }

      _resetForm();
      return;
    }

    if (isPurchase || isReturn) {
      final item = _buildPurchaseItem();
      if (item == null) return;

      if (state.editingItem != null) {
        notifier.updateItem(state.editingItem!, item);
        notifier.stopEditing();
      } else {
        final error = await notifier.addProduct(
          productId: item.productId,
          productName: item.productName,
          qty: item.quantity,
          costPrice: item.costPrice,
          expiry: item.expiry,
        );

        if (error != null && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error), backgroundColor: Colors.red),
          );
          return;
        }
      }

      _resetForm();
      return;
    }

    if (isTransfer) {
      final error = await notifier.addProduct(
        productId: selectedProduct!.id,
        productName: selectedProduct!.name,
        qty: qty,
      );

      if (error != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: Colors.red),
        );
        return;
      }

      _resetForm();
      return;
    }

    if (isAdjustment) {
      if (isAdjustmentIncrease == null) {
        _showError("Select adjustment type");
        return;
      }

      double? cost;
      DateTime? expiry;

      if (isAdjustmentIn) {
        cost = double.tryParse(costController.text);
        if (cost == null || cost <= 0) {
          _showError("Enter valid cost price");
          return;
        }

        if (selectedExpiry == null) {
          _showError("Select expiry date");
          return;
        }

        expiry = selectedExpiry;
      }

      final error = await notifier.addProduct(
        productId: selectedProduct!.id,
        productName: selectedProduct!.name,
        qty: qty,
        costPrice: cost,
        expiry: expiry,
        isIncrease: isAdjustmentIncrease,
        selectedBatchId: isAdjustmentOut ? selectedBatchId : null,
      );

      if (error != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: Colors.red),
        );
        return;
      }

      _resetForm();
    }
  }

  Future<void> _saveInvoice() async {
    final state = ref.read(invoiceProvider);

    if (state.items.isEmpty) {
      _showError("أضف منتج واحد على الأقل");
      return;
    }

    if (isTransfer) {
      if (state.toPharmacyId == null || state.toPharmacyId!.isEmpty) {
        _showError("اختار الصيدلية المحول إليها");
        return;
      }

      if (state.fromPharmacyId == state.toPharmacyId) {
        _showError("مينفعش التحويل لنفس الصيدلية");
        return;
      }
    }

    final request = CompleteInvoiceRequest(
      type: widget.type,
      pharmacyId: widget.pharmacyId,
      fromPharmacyId: state.fromPharmacyId,
      toPharmacyId: state.toPharmacyId,
      notes:
          notesController.text.trim().isEmpty
              ? null
              : notesController.text.trim(),
      items: state.items,
    );

    try {
      final useCase = ref.read(completeInvoiceUseCaseProvider);
      await useCase(request);

      final affectedProductIds = state.items.map((e) => e.productId);

      invalidateAfterInvoiceSaved(
        ref,
        pharmacyId: widget.pharmacyId,
        productIds: affectedProductIds,
        toPharmacyId:
            state.type == InvoiceType.transfer ? state.toPharmacyId : null,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invoice saved successfully")),
      );

      ref.read(invoiceProvider.notifier).clear();
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(getErrorMessage(e)),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
