import 'package:flutter/material.dart';
import 'core/storage/token_storage.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';
import 'screens/anamnesis_screen.dart';

void main() {
  runApp(const MovilGymApp());
}

class MovilGymApp extends StatelessWidget {
  const MovilGymApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MovilGym SaaS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.deepOrange,
        useMaterial3: true,
      ),
      home: const SplashRouter(),
    );
  }
}

class SplashRouter extends StatefulWidget {
  const SplashRouter({super.key});

  @override
  State<SplashRouter> createState() => _SplashRouterState();
}

class _SplashRouterState extends State<SplashRouter> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final token = await TokenStorage.getToken();
    if (token == null || token.isEmpty) {
      _goTo(const LoginScreen());
      return;
    }

    try {
      final tieneAnamnesis = await AuthService().tieneAnamnesis();
      _goTo(tieneAnamnesis ? const HomeScreen() : const AnamnesisScreen());
    } catch (_) {
      _goTo(const LoginScreen());
    }
  }

  void _goTo(Widget screen) {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}