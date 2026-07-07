import 'package:flutter/material.dart';

import '../../app/app_colors.dart';
import '../../app/cura_cart_app.dart';
import '../../features/auth/registration_screen.dart';
import '../../features/shell/app_shell.dart';
import '../../shared/widgets/app_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static const route = '/login';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool rememberMe = false;
  bool hidePassword = true;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  /// Attempts local demo login and shows a friendly error if validation fails.
  Future<void> _login() async {
    final message = await AppStateScope.of(
      context,
    ).login(email.text, password.text, rememberMe);
    if (!mounted) return;
    if (message != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      return;
    }
    Navigator.of(context).pushReplacementNamed(AppShell.route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 120, 24, 24),
          children: [
            const Center(child: BrandLogo(size: 76)),
            const SizedBox(height: 18),
            const Center(
              child: Text(
                'Cura Cart',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: 64),
            const Text(
              'Welcome back',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            const Text(
              'Sign in to your account',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, color: AppColors.onSurfaceVariant),
            ),
            const SizedBox(height: 56),
            AppTextField(
              controller: email,
              hint: 'Email address',
              icon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              height: 52,
            ),
            const SizedBox(height: 18),
            AppTextField(
              controller: password,
              hint: 'Password',
              icon: Icons.lock_outline_rounded,
              obscureText: hidePassword,
              height: 52,
              suffix: IconButton(
                onPressed: () => setState(() => hidePassword = !hidePassword),
                icon: Icon(
                  hidePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Checkbox(
                  value: rememberMe,
                  onChanged: (value) =>
                      setState(() => rememberMe = value ?? false),
                ),
                const Expanded(
                  child: Text(
                    'Keep me signed in',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => const AlertDialog(
                      title: Text('Local demo account'),
                      content: Text(
                        'Use alex.oladele@example.com with password password, or create a new local account.',
                      ),
                    ),
                  ),
                  child: const Text(
                    'Forgot password?',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            PrimaryButton(label: 'Sign In', onPressed: _login),
            const SizedBox(height: 52),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Don't have an account? ",
                  style: TextStyle(fontSize: 16),
                ),
                TextButton(
                  onPressed: () =>
                      Navigator.of(context).pushNamed(RegistrationScreen.route),
                  child: const Text(
                    'Register',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
