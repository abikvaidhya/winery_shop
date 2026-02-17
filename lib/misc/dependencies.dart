import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:winery_shop/models/product.dart';
import '../misc/constants.dart';

final services = GetIt.instance;

initializeDependencies() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter(); // initialize hive for local storage

  Hive.registerAdapter(
    ProductAdapter(),
  ); // register hive box adapter for product

  // await Hive.deleteBoxFromDisk(products); // delete box instance, TO BE DONE ONCE CHANGES ARE MADE TO THE BOX

  await Hive.openBox<Product>(products); // initialize box for hive

  // supabase initialization
  final sb = await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnnonKey,
  );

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
