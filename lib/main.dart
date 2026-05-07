import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'core/theme.dart';
import 'screens/auth/splash_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
      ],
      child: const VitalCareApp(),
    ),
  );
}

class VitalCareApp extends StatelessWidget {
  const VitalCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VitalCare',
      debugShowCheckedModeBanner: false,
      theme: VitalTheme.light,
      home: const SplashScreen(),
    );
  }
}