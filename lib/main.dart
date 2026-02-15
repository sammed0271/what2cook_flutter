import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'src/services/auth_provider.dart';
import 'src/services/auth_service.dart';
import 'src/ui/home_page.dart';
import 'src/ui/login_page.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final authService = AuthService();
  final authProvider = AuthProvider(authService);

  await authProvider.initialize();

  runApp(
    ChangeNotifierProvider.value(
      value: authProvider,
      child: const What2CookApp(),
    ),
  );
}

class What2CookApp extends StatelessWidget {
  const What2CookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'What2Cook',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue.shade800),
        scaffoldBackgroundColor: const Color.fromARGB(255, 251, 252, 253),
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
        ),
      ),
      home: const AuthenticationWrapper(),
    );
  }
}

class AuthenticationWrapper extends StatelessWidget {
  const AuthenticationWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (auth.state.isLoading) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return auth.isAuthenticated ? const HomePage() : const LoginPage();
      },
    );
  }
}
