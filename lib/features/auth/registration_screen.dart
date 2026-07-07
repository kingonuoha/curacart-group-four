import 'package:flutter/material.dart';

import '../../app/app_colors.dart';
import '../../app/cura_cart_app.dart';
import '../../features/shell/app_shell.dart';
import '../../shared/widgets/app_widgets.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  static const route = '/register';

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final fullName = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();
  bool hidePassword = true;
  bool hideConfirm = true;

  @override
  void dispose() {
    fullName.dispose();
    email.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  /// Creates a local account after validating the registration form.
  Future<void> _register() async {
    final message = await AppStateScope.of(
      context,
    ).register(fullName.text, email.text, password.text, confirm.text);
    if (!mounted) return;
    if (message != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      return;
    }
    Navigator.of(context).pushNamedAndRemoveUntil(AppShell.route, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 44, 24, 24),
          children: [
            const Text(
              'Create account',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 34,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Join Cura Cart to start ordering',
              style: TextStyle(fontSize: 20, color: AppColors.onSurfaceVariant),
            ),
            const SizedBox(height: 56),
            AppTextField(
              controller: fullName,
              hint: 'Full Name',
              icon: Icons.person_outline_rounded,
              height: 52,
            ),
            const SizedBox(height: 18),
            AppTextField(
              controller: email,
              hint: 'Email Address',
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
            AppTextField(
              controller: confirm,
              hint: 'Confirm Password',
              icon: Icons.lock_outline_rounded,
              obscureText: hideConfirm,
              height: 52,
              suffix: IconButton(
                onPressed: () => setState(() => hideConfirm = !hideConfirm),
                icon: Icon(
                  hideConfirm
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            const SizedBox(height: 180),
            PrimaryButton(label: 'Create Account', backgroundColor: AppColors.primaryContainer, onPressed: _register),
            const SizedBox(height: 44),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Already have an account? ',
                  style: TextStyle(fontSize: 16),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'Sign In',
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
