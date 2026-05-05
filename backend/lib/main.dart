import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/session_service.dart';
import 'utils/app_theme.dart';
import 'utils/app_colors.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/setup_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const RecetasApp());
}

class RecetasApp extends StatelessWidget {
  const RecetasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Recetas con IA',
      theme: AppTheme.lightTheme,
      home: const SplashRouter(),
    );
  }
}

/// Evalúa el estado de sesión al arrancar y redirige:
///  1. Sin sesión            → LoginScreen
///  2. Primera vez (sin setup) → SetupScreen
///  3. Todo OK               → HomeScreen
class SplashRouter extends StatefulWidget {
  const SplashRouter({super.key});

  @override
  State<SplashRouter> createState() => _SplashRouterState();
}

class _SplashRouterState extends State<SplashRouter> {
  @override
  void initState() {
    super.initState();
    _resolveInitialRoute();
  }

  Future<void> _resolveInitialRoute() async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    final session = SessionService();

    final isLoggedIn = await session.isLoggedIn();
    if (!isLoggedIn) { _navigate(const LoginScreen()); return; }

    final userId = await session.getUserId();
    if (userId == null) { _navigate(const LoginScreen()); return; }

    final setupDone = await session.isSetupDone(userId);
    if (!setupDone) { _navigate(const SetupScreen(isFirstTime: true)); return; }

    _navigate(const HomeScreen());
  }

  void _navigate(Widget screen) {
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryLight,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'lib/assets/images/logo.png',
              height: 120,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.restaurant_menu, size: 80, color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 32),
            const CircularProgressIndicator(color: AppColors.primary, strokeWidth: 3),
          ],
        ),
      ),
    );
  }
}
