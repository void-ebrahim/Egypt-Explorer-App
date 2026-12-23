import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_strings.dart';
import '../../services/auth_service.dart';
import '../../widgets/common.dart';
import '../auth/login_screen.dart';
import '../main_shell.dart';

/// First screen: logo, then
///   - signed in before?  -> load the user's data -> MainShell
///   - not signed in?     -> LoginScreen
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    setState(() => _failed = false);
    await Future.delayed(
        const Duration(milliseconds: 1200)); // show the logo a moment

    if (!AuthService.instance.isSignedIn) {
      _goTo(const LoginScreen());
      return;
    }
    try {
      await MainShell.loadUserData();
      _goTo(const MainShell());
    } catch (error) {
      debugPrint('Splash: could not load user data: $error');
      if (AuthService.isSessionError(error)) {
        // The saved session expired or was revoked -> ask the user to sign in again
        await AuthService.instance.signOutLocally();
        _goTo(const LoginScreen());
      } else if (mounted) {
        setState(() => _failed = true); // network problem -> show "Try again"
      }
    }
  }

  void _goTo(Widget screen) {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => screen,
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: SafeArea(
        child: SizedBox(
          width: double
              .infinity, // full width, so everything is centered horizontally
          child: Column(
            children: [
              const Spacer(),
              const AppLogo(size: 76),
              const SizedBox(height: 22),
              const Text('Egypt Explorer',
                  style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppColors.white)),
              const SizedBox(height: 8),
              const Text('DISCOVER EGYPT',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 3,
                      color: AppColors.gold)),
              const Spacer(),
              if (_failed) ...[
                Text('No internet connection'.tr(context),
                    style: const TextStyle(color: AppColors.white)),
                const SizedBox(height: 12),
                SizedBox(
                    width: 160,
                    child: PrimaryButton(
                        label: 'Try again'.tr(context), onTap: _start)),
              ] else
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.2, color: AppColors.gold),
                ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gold rounded tile with the sparkle icon (the app logo).
class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({super.key, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.gold,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: const [
          BoxShadow(
              color: Color(0x40D9A13B), blurRadius: 20, offset: Offset(0, 6))
        ],
      ),
      child: Icon(Icons.auto_awesome, size: size * 0.5, color: AppColors.navy),
    );
  }
}
