import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:firebase_core/firebase_core.dart';
import 'providers/auth_provider.dart';
import 'providers/tasks_provider.dart';
import 'providers/expenses_provider.dart';
import 'views/home/splash_screen.dart';

import 'firebase_options.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  ); // Uncomment after running flutterfire configure
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TasksProvider()),
        ChangeNotifierProvider(create: (_) => ExpensesProvider()),
      ],
      child: const ColocApp(),
    ),
  );
}

class ColocApp extends StatelessWidget {
  const ColocApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Coloc App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Inter',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1), // Primary Indigo
          secondary: const Color(0xFFF97316), // Secondary Orange
          background: const Color(0xFFF8FAFC), // Slate 50
        ),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
