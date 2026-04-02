import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_manager/domain/invoices/invoice_state.dart';
import 'package:pharmacy_manager/providers/add_item_usecase_provider.dart';
import 'package:pharmacy_manager/providers/invoice_item_notifier.dart';

final invoiceProvider =
    StateNotifierProvider<InvoiceItemNotifier, InvoiceState>((ref) {
  final addItemUseCase = ref.read(addItemUseCaseProvider);
  return InvoiceItemNotifier(addItemUseCase: addItemUseCase);
});