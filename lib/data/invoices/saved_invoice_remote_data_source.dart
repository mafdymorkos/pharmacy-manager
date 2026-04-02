import 'package:pharmacy_manager/core/errors/run_app_guard.dart';
import 'package:pharmacy_manager/core/supabase/supabase_client.dart';
import 'package:pharmacy_manager/models/invoice_item_model.dart';
import 'package:pharmacy_manager/models/saved_invoice_model.dart';

class SavedInvoiceRemoteDataSource {
  final _client = SupabaseConfig.client;

  Future<List<SavedInvoiceModel>> getInvoicesByPharmacy(String pharmacyId) {
    return runAppGuard(() async {
      final ownRes = await _client
          .from('invoices')
          .select()
          .eq('pharmacy_id', pharmacyId);

      final inboundTransferRes = await _client
          .from('invoices')
          .select()
          .eq('type', 'transfer')
          .eq('to_pharmacy_id', pharmacyId)
          .neq('pharmacy_id', pharmacyId);

      final Map<String, SavedInvoiceModel> merged = {};

      for (final row in (ownRes as List)) {
        final invoice = SavedInvoiceModel.fromMap(row);
        merged[invoice.id] = invoice;
      }

      for (final row in (inboundTransferRes as List)) {
        final invoice = SavedInvoiceModel.fromMap(row);
        merged[invoice.id] = invoice;
      }

      final invoices =
          merged.values.toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return invoices;
    });
  }

  Future<List<InvoiceItem>> getInvoiceItems(String invoiceId) {
    return runAppGuard(() async {
      final res = await _client
          .from('invoice_items')
          .select()
          .eq('invoice_id', invoiceId);

      return (res as List).map((e) => InvoiceItem.fromMap(e)).toList();
    });
  }

  Future<SavedInvoiceModel> getInvoiceById(String invoiceId) {
    return runAppGuard(() async {
      final res =
          await _client.from('invoices').select().eq('id', invoiceId).single();

      return SavedInvoiceModel.fromMap(res);
    });
  }

  Future<Map<String, int>> getReturnedQuantitiesForSaleItems(
    List<String> sourceInvoiceItemIds,
  ) {
    return runAppGuard(() async {
      if (sourceInvoiceItemIds.isEmpty) return {};

      final res = await _client
          .from('invoice_items')
          .select(
            'source_invoice_item_id, quantity, parent_invoice:invoices!invoice_items_invoice_id_fkey!inner(type)',
          )
          .inFilter('source_invoice_item_id', sourceInvoiceItemIds)
          .eq('parent_invoice.type', 'return');

      final Map<String, int> result = {};

      for (final row in (res as List)) {
        final map = row as Map<String, dynamic>;
        final sourceId = map['source_invoice_item_id'] as String?;
        final qty = (map['quantity'] as num?)?.toInt() ?? 0;

        if (sourceId == null) continue;

        result[sourceId] = (result[sourceId] ?? 0) + qty;
      }

      return result;
    });
  }
}
