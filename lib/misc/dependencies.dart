import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timezone/data/latest.dart' as tz;
import '../misc/constants.dart';

final services = GetIt.instance;

initializeDependencies() async {
  WidgetsFlutterBinding.ensureInitialized();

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
