import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String url = 'https://ldjyicnkcvxtktbmcuxl.supabase.co';
  static const String anonKey = 'sb_publishable_y0Pf-5zeeQjRZXEaBl-w2Q_BaKNelay';

  static Future<void> init() async {
    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
    );
  }

  static SupabaseClient get client =>
      Supabase.instance.client;
}
