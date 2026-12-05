import 'package:flutter/material.dart';
import 'package:flutter_application_1/features/auth/presentation/pages/student_auth_page.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF2E7D32);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Green Basket',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F9F5),
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
          primary: green,
          onSurface: const Color(0xFF20352A),
        ),
        fontFamily: 'Roboto',
      ),
      home: const StudentAuthPage(),
    );
  }
}
