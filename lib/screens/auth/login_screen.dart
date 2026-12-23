import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_strings.dart';
import '../../core/app_text_styles.dart';
import '../../services/auth_service.dart';
import '../../widgets/common.dart';
import '../main_shell.dart';
import '../splash/splash_screen.dart';
import 'signup_screen.dart';

/// Sign in with email + password (Supabase Auth).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _hidePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final String email = _emailController.text.trim();
    final String password = _passwordController.text;

    // 1. Check the form
    if (!email.contains('@') || password.isEmpty) {
      showMessage(context, 'Please enter your email and password.');
      return;
    }

    // 2. Ask Supabase
    setState(() => _isLoading = true);
    final String? error =
        await AuthService.instance.signIn(email: email, password: password);
    if (error != null) {
      setState(() => _isLoading = false);
      if (mounted) showMessage(context, error);
      return;
    }

    // 3. Load the user's data and open the app
    try {
      await MainShell.loadUserData();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainShell()),
        (route) => false,
      );
    } catch (_) {
      setState(() => _isLoading = false);
      if (mounted) {
        showMessage(context, 'Could not load your account. Please try again.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            const AuthHeroImage(),
            const SizedBox(height: 26),
            Text('WELCOME BACK'.tr(context), style: AppTextStyles.overline),
            const SizedBox(height: 6),
            Text('Sign in'.tr(context), style: AppTextStyles.pageTitle),
            const SizedBox(height: 6),
            Text(
                'Your trips, favorites and chats are waiting for you.'
                    .tr(context),
                style: AppTextStyles.small),
            const SizedBox(height: 22),
            AppTextField(
              controller: _emailController,
              hint: 'Email address'.tr(context),
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              fillColor: AppColors.beige,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _passwordController,
              hint: 'Password'.tr(context),
              icon: Icons.lock_outline,
              obscure: _hidePassword,
              fillColor: AppColors.beige,
              suffix: GestureDetector(
                onTap: () => setState(() => _hidePassword = !_hidePassword),
                child: Icon(
                    _hidePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                    color: AppColors.textGrey),
              ),
            ),
            const SizedBox(height: 22),
            PrimaryButton(
                label: 'Sign in'.tr(context),
                icon: Icons.login_rounded,
                isLoading: _isLoading,
                onTap: _signIn),
            const SizedBox(height: 18),
            AuthSwitchLink(
              question: 'New to Egypt Explorer? ',
              action: 'Create account',
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SignUpScreen())),
            ),
          ],
        ),
      ),
    );
  }
}

/// Photo card with the logo, used at the top of Login & Sign up.
class AuthHeroImage extends StatelessWidget {
  final double height;

  const AuthHeroImage({super.key, this.height = 210});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(22)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const AppImage('assets/images/pyramids.jpg'),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x330B1520), Color(0xDD0B1520)],
              ),
            ),
          ),
          Positioned(
            left: 18,
            bottom: 18,
            child: Row(
              children: [
                const AppLogo(size: 42),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Egypt Explorer',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.white)),
                    SizedBox(height: 2),
                    Text('DISCOVER EGYPT'.tr(context),
                        style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                            color: AppColors.gold)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "New here? Create account" line.
class AuthSwitchLink extends StatelessWidget {
  final String question;
  final String action;
  final VoidCallback onTap;

  const AuthSwitchLink(
      {super.key,
      required this.question,
      required this.action,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: onTap,
        child: RichText(
          text: TextSpan(
            style: const TextStyle(fontFamily: 'Manrope', fontSize: 12.5),
            children: [
              TextSpan(
                  text: question,
                  style: const TextStyle(
                      color: AppColors.textGrey, fontWeight: FontWeight.w500)),
              TextSpan(
                  text: action,
                  style: const TextStyle(
                      color: AppColors.gold, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      ),
    );
  }
}
