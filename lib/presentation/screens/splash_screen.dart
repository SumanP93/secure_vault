import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../providers/biometric_provider.dart';
import '../providers/account_provider.dart';
import 'biometric_lock_screen.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(duration: const Duration(milliseconds: 1500), vsync: this);

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _controller.forward();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    final biometricProvider = context.read<BiometricProvider>();
    final accountProvider = context.read<AccountProvider>();

    // Initialize biometric
    await biometricProvider.initialize();

    // Small delay for splash animation
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    print(
      'Checking Biometric Lock ------------------------ ${biometricProvider.isEnabled} ${biometricProvider.isAvailable}',
    );

    // Navigate based on biometric status
    if (biometricProvider.isAvailable && biometricProvider.isEnabled) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const BiometricLockScreen()));
    } else {
      // Load accounts and go to home
      await accountProvider.loadAccounts();
      if (!mounted) return;

      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Icon(Icons.lock_rounded, size: 70, color: Colors.white),
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'SecureVault',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Your Passwords, Secured',
                    style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.8), letterSpacing: 0.5),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
