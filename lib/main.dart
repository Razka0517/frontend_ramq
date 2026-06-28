import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/landing/presentation/pages/landing_page.dart';
import './features/pendaftaran/pages/dashboard_page.dart';
import 'features/auth/presentation/providers/auth_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final authProvider = AuthProvider();
  await authProvider.checkLoginStatus();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return MaterialApp(
      title: 'SIPMB Ma\'had Rafifah Andalusia MQ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      // FIX ALUR: Jika status true langsung kunci di dashboard, jika logout balik ke landing
      home: authProvider.isLoggedIn 
          ? const DashboardPage() 
          : const LandingPage(),
    );
  }
}