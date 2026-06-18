import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'pages/mapa_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://dgdifishyknuaktxbire.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImRnZGlmaXNoeWtudWFrdHhiaXJlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODEyMTcyNzcsImV4cCI6MjA5Njc5MzI3N30.4yyY2-t8HMabk8DhzZLUMjxiCGv3m2f_WM3uOfTJnhY',
  );

  runApp(const IFPIBusApp());
}

class IFPIBusApp extends StatelessWidget {
  const IFPIBusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'IFPI Bus',

      theme: ThemeData(
        primaryColor: const Color(0xFF006633),

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF006633),
        ),

        useMaterial3: true,
      ),

      home: const MapaPage(),
    );
  }
}