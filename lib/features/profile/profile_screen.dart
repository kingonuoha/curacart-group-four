import 'package:flutter/material.dart';

import '../../app/app_colors.dart';
import '../../app/cura_cart_app.dart';
import '../../features/auth/login_screen.dart';
import '../../features/orders/order_history_screen.dart';
import '../../shared/widgets/country_picker.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.onTabChange});

  final ValueChanged<int> onTabChange;

  /// Opens a local edit form and saves profile changes to persisted app state.
  void _editProfile(BuildContext context) {
    final state = AppStateScope.of(context);
    final user = state.currentUser;
    final name = TextEditingController(text: user?.fullName ?? '');
    final email = TextEditingController(text: user?.email ?? '');
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(sheetContext).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Edit Profile',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: name,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.person_outline_rounded),
                hintText: 'Full name',
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: email,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.mail_outline_rounded),
                hintText: 'Email address',
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () async {
                  await state.updateProfile(name.text, email.text);
                  if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                },
                child: const Text('Save Profile'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final user = state.currentUser;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 44, 20, 36),
            decoration: const BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Column(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 58,
                      backgroundColor: AppColors.surfaceContainer,
                      child: Text(
                        user?.avatarInitials ?? 'CC',
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 4,
                      child: CircleAvatar(
                        backgroundColor: Colors.white,
                        child: IconButton(
                          onPressed: () => _editProfile(context),
                          icon: const Icon(
                            Icons.edit_rounded,
                            color: AppColors.primary,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  user?.fullName ?? 'Guest User',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  user?.email ?? 'No email',
                  style: const TextStyle(
                    color: AppColors.inversePrimary,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _ProfileGroup(
                  children: [
                    _ProfileRow(
                      icon: Icons.person_outline_rounded,
                      label: 'Edit Profile',
                      onTap: () => _editProfile(context),
                    ),
                    _ProfileRow(
                      icon: Icons.receipt_long_rounded,
                      label: 'My Orders',
                      onTap: () => Navigator.of(context).pushNamed(
                        OrderHistoryScreen.route,
                      ),
                    ),
                    _ProfileRow(
                      icon: Icons.notifications_none_rounded,
                      label: 'Notifications',
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Notifications are local-only in this version.',
                          ),
                        ),
                      ),
                    ),
                    _ProfileRow(
                      icon: Icons.help_outline_rounded,
                      label: 'Help & Support',
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'For urgent health needs, contact a qualified professional.',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                _ProfileGroup(
                  children: [
                    CountryPicker(
                      onSelected: (country) {
                        // could save to user preferences in future
                      },
                    ),
                    SwitchListTile(
                      value: state.darkMode,
                      onChanged: state.setDarkMode,
                      secondary: const Icon(
                        Icons.dark_mode_outlined,
                        color: AppColors.primary,
                      ),
                      title: const Text(
                        'Dark Mode',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    const ListTile(
                      leading: Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.primary,
                      ),
                      title: Text(
                        'App Version',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      trailing: Text('v1.0.0'),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                OutlinedButton.icon(
                  onPressed: () async {
                    await state.logout();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Logged out successfully.')),
                      );
                      Navigator.of(context).pushNamedAndRemoveUntil(
                        LoginScreen.route,
                        (_) => false,
                      );
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(64),
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.errorContainer),
                  ),
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text(
                    'Logout',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileGroup extends StatelessWidget {
  const _ProfileGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(child: Column(children: children));
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
