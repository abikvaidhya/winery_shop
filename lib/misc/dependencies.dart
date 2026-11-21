import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timezone/data/latest.dart' as tz;

import '../misc/constants.dart';
import '../models/product.dart';

final services = GetIt.instance;

initializeDependencies() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter(); // initialize hive for local storage

  Hive.registerAdapter(
    ProductAdapter(),
  ); // register hive box adapter for product

  // await Hive.deleteBoxFromDisk(products); // delete box instance, TO BE DONE ONCE CHANGES ARE MADE TO THE BOX

  await Hive.openBox<Product>(products); // initialize box for hive

  await dotenv.load(
    fileName: ".credentials",
  ); // get credentials from credentials environmental file

  // supabase initialization
  final sb = await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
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
