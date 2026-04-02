import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/supabase/supabase_client.dart';

import 'features/pharmacy/presentation/pharmacy_list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // init supabase
  await SupabaseConfig.init();

  // مهم جدًا: ProviderScope يلف كل التطبيق
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      initialRoute: '/pharmacy_list',

      routes: {
        '/pharmacy_list': (_) => const PharmacyListScreen(),
        // '/invoice_list': (_) => const InvoiceListScreen(),
        // '/stocktaking': (_) => const StocktakingScreen(),
        // '/reports': (_) => const ReportsScreen(),
      },
    );
  }
}
