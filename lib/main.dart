import 'package:flutter/material.dart';
import 'package:coffe_vision_app/screens/home_screen.dart';
import 'package:coffe_vision_app/services/supabase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar Supabase
  try {
    await SupabaseService.initialize();
    print('Supabase inicializado correctamente');
  } catch (e) {
    print('Error al inicializar Supabase: $e');
  }
  
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Coffee Vision',
      theme: ThemeData(primarySwatch: Colors.brown),
      home: HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}