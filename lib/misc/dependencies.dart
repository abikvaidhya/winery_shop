import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timezone/data/latest.dart' as tz;

import '../misc/constants.dart';
import '../models/product.dart';

final services = GetIt.instance;

String supabaseUrl = '', supabaseKey = '';

initializeDependencies() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Run Hive initialization and dotenv loading concurrently
  await Future.wait([
    Hive.initFlutter().then((_) async {
      Hive.registerAdapter(ProductAdapter());
      await Hive.openBox<Product>(products);
    }),

    dotenv.load(fileName: "lib/misc/.credentials").catchError((e) {
      // on error, default to environmental variable
      supabaseUrl = String.fromEnvironment('SUPABASE_URL');
      supabaseKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
    }),
  ]);

  supabaseUrl = dotenv.env['SUPABASE_URL'] ?? supabaseUrl;
  supabaseKey = dotenv.env['SUPABASE_ANON_KEY'] ?? supabaseKey;

  // supabase initialization
  final sb = await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);

  tz.initializeTimeZones(); // timezone adjustment initialization

  services.registerLazySingleton<SupabaseClient>(
    () => sb.client,
  ); // create lazy singleton for supabase client
}

class SB {
  Supabase supabase = Supabase.instance;

  SB._(); // create singleton

  static final instance = SB._(); // instantiate singleton class
}
