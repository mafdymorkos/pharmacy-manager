import 'package:pharmacy_manager/core/errors/run_app_guard.dart';
import 'package:pharmacy_manager/core/supabase/supabase_client.dart';
import 'package:pharmacy_manager/domain/invoices/complete_invoice_request.dart';

class InvoiceRemoteDataSource {
  final _client = SupabaseConfig.client;

  Future<String> completeInvoice(CompleteInvoiceRequest request) {
    return runAppGuard(() async {
      final result = await _client.rpc(
        'complete_invoice',
        params: request.toRpcMap(),
      );

      if (result == null) {
        throw Exception('لم يتم إرجاع invoice id من قاعدة البيانات');
      }

      return result.toString();
    });
  }
}
