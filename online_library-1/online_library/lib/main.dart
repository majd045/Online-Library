import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app_routes.dart';
import 'Theme/app_theme.dart';


final supabase = Supabase.instance.client;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://dlfrafvfhhanoxyrvves.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImRsZnJhZnZmaGhhbm94eXJ2dmVzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODA2NTYzNjgsImV4cCI6MjA5NjIzMjM2OH0.8jfIfrcjol2MEoKI4xY4ubjA291ed4k3uA5G8SfgajU',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}
