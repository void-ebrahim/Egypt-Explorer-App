import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_strings.dart';
import '../../core/app_text_styles.dart';
import '../../services/auth_service.dart';
import '../../widgets/common.dart';
import '../main_shell.dart';
import 'login_screen.dart'; // shared AuthHeroImage & AuthSwitchLink

/// Create a new account (Supabase Auth).
/// After sign up, the database trigger creates the profile automatically.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _hidePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Returns an error message, or null if the form is OK.
  String? _validate() {
    if (_nameController.text.trim().length < 2) {
      return 'Please enter your full name.';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
        .hasMatch(_emailController.text.trim())) {
      return 'Please enter a valid email address.';
    }
    if (_passwordController.text.length < 6) {
      return 'The password must have at least 6 characters.';
    }
    return null;
  }

  Future<void> _signUp() async {
    final String? formError = _validate();
    if (formError != null) {
      showMessage(context, formError);
      return;
    }

    setState(() => _isLoading = true);
    final String? error = await AuthService.instance.signUp(
      fullName: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (error != null) {
      setState(() => _isLoading = false);
      if (mounted) showMessage(context, error);
      return;
    }

    try {
      await MainShell.loadUserData();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainShell()),
        (route) => false,
      );
    } catch (_) {
      setState(() => _isLoading = false);
      if (mounted) showMessage(context, 'Account created. Please sign in.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: CircleIconButton(
                  icon: Icons.arrow_back, onTap: () => Navigator.pop(context)),
            ),
            const SizedBox(height: 14),
            const AuthHeroImage(height: 150),
            const SizedBox(height: 24),
            Text('JOIN EGYPT EXPLORER'.tr(context),
                style: AppTextStyles.overline),
            const SizedBox(height: 6),
            Text('Create account'.tr(context), style: AppTextStyles.pageTitle),
            const SizedBox(height: 6),
            Text(
                'Save trips, favorite places and chat with Nefertari.'
                    .tr(context),
                style: AppTextStyles.small),
            const SizedBox(height: 22),
            AppTextField(
              controller: _nameController,
              hint: 'Full name'.tr(context),
              icon: Icons.person_outline,
              fillColor: AppColors.beige,
            ),
            const SizedBox(height: 12),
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
              hint: 'Password (6+ characters)'.tr(context),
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
                label: 'Create account'.tr(context),
                icon: Icons.person_add_alt_1_outlined,
                isLoading: _isLoading,
                onTap: _signUp),
            const SizedBox(height: 18),
            AuthSwitchLink(
              question: 'Already have an account? ',
              action: 'Sign in',
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
