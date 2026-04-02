import 'package:pharmacy_manager/core/errors/run_app_guard.dart';
import 'package:pharmacy_manager/core/supabase/supabase_client.dart';
import 'package:pharmacy_manager/models/report_query_model.dart';
import 'package:pharmacy_manager/models/report_summary_model.dart';
import 'package:pharmacy_manager/models/top_selling_product_model.dart';

class ReportsRemoteDataSource {
  final _client = SupabaseConfig.client;

  dynamic _applyDateRange(
    dynamic query,
    ReportQueryModel reportQuery, {
    String column = 'created_at',
  }) {
    final startDate = reportQuery.startDate;
    final endDate = reportQuery.endDate;

    if (startDate != null) {
      query = query.gte(column, startDate.toIso8601String());
    }

    if (endDate != null) {
      query = query.lte(column, endDate.toIso8601String());
    }

    return query;
  }

  Future<ReportSummaryModel> getSummary({
    required ReportQueryModel queryModel,
  }) {
    return runAppGuard(() async {
      dynamic ownInvoicesQuery = _client
          .from('invoices')
          .select('id, type, total_amount, profit, created_at')
          .eq('pharmacy_id', queryModel.pharmacyId);

      ownInvoicesQuery = _applyDateRange(ownInvoicesQuery, queryModel);

      final ownInvoicesRes = await ownInvoicesQuery;

      dynamic inboundTransfersQuery = _client
          .from('invoices')
          .select('id, type, total_amount, profit, created_at')
          .eq('type', 'transfer')
          .eq('to_pharmacy_id', queryModel.pharmacyId)
          .neq('pharmacy_id', queryModel.pharmacyId);

      inboundTransfersQuery = _applyDateRange(
        inboundTransfersQuery,
        queryModel,
      );

      final inboundTransfersRes = await inboundTransfersQuery;

      final Map<String, Map<String, dynamic>> mergedInvoices = {};

      for (final row in (ownInvoicesRes as List)) {
        final map = row as Map<String, dynamic>;
        mergedInvoices[map['id'] as String] = map;
      }

      for (final row in (inboundTransfersRes as List)) {
        final map = row as Map<String, dynamic>;
        mergedInvoices[map['id'] as String] = map;
      }

      double totalSales = 0;
      double totalPurchases = 0;
      double totalProfit = 0;
      final invoiceCount = mergedInvoices.length;

      for (final map in mergedInvoices.values) {
        final type = map['type'] as String? ?? '';
        final totalAmount = (map['total_amount'] as num?)?.toDouble() ?? 0;
        final profit = (map['profit'] as num?)?.toDouble() ?? 0;

        if (type == 'out' || type == 'return') {
          totalSales += totalAmount;
          totalProfit += profit;
        } else if (type == 'in') {
          totalPurchases += totalAmount;
        }
      }

      final batchesRes = await _client
          .from('product_batches')
          .select('quantity, cost_price')
          .eq('pharmacy_id', queryModel.pharmacyId)
          .gt('quantity', 0);

      double inventoryValue = 0;

      for (final row in (batchesRes as List)) {
        final map = row as Map<String, dynamic>;
        final qty = (map['quantity'] as num?)?.toInt() ?? 0;
        final cost = (map['cost_price'] as num?)?.toDouble() ?? 0;
        inventoryValue += qty * cost;
      }

      return ReportSummaryModel(
        totalSales: totalSales,
        totalPurchases: totalPurchases,
        totalProfit: totalProfit,
        invoiceCount: invoiceCount,
        inventoryValue: inventoryValue,
      );
    });
  }

  Future<List<TopSellingProductModel>> getTopSellingProducts({
    required ReportQueryModel queryModel,
  }) {
    return runAppGuard(() async {
      dynamic query = _client
          .from('invoice_items')
          .select(
            'product_id, product_name, company, quantity, line_total, line_profit, parent_invoice:invoices!invoice_items_invoice_id_fkey!inner(pharmacy_id, type, created_at)',
          )
          .eq('parent_invoice.pharmacy_id', queryModel.pharmacyId)
          .inFilter('parent_invoice.type', ['out', 'return']);

      query = _applyDateRange(
        query,
        queryModel,
        column: 'parent_invoice.created_at',
      );

      final res = await query;

      final Map<String, TopSellingProductModel> aggregated = {};

      for (final row in (res as List)) {
        final map = row as Map<String, dynamic>;
        final parentInvoice =
            map['parent_invoice'] as Map<String, dynamic>? ?? const {};

        final type = parentInvoice['type'] as String? ?? 'out';
        final sign = type == 'return' ? -1 : 1;

        final productId = map['product_id'] as String;
        final productName = map['product_name'] as String? ?? '';
        final company = map['company'] as String?;
        final quantity = ((map['quantity'] as num?)?.toInt() ?? 0) * sign;
        final totalSales = (map['line_total'] as num?)?.toDouble() ?? 0;
        final totalProfit = (map['line_profit'] as num?)?.toDouble() ?? 0;

        final existing = aggregated[productId];

        if (existing == null) {
          aggregated[productId] = TopSellingProductModel(
            productId: productId,
            productName: productName,
            company: company,
            quantitySold: quantity,
            totalSales: totalSales,
            totalProfit: totalProfit,
          );
        } else {
          aggregated[productId] = existing.copyWith(
            quantitySold: existing.quantitySold + quantity,
            totalSales: existing.totalSales + totalSales,
            totalProfit: existing.totalProfit + totalProfit,
          );
        }
      }

      final result =
          aggregated.values.where((e) => e.quantitySold > 0).toList()
            ..sort((a, b) {
              final qtyCompare = b.quantitySold.compareTo(a.quantitySold);
              if (qtyCompare != 0) return qtyCompare;
              return b.totalSales.compareTo(a.totalSales);
            });

      return result.take(10).toList();
    });
  }
}
