// lib/screens/shared/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../app/routes.dart';
import '../../services/gemini_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  String _selectedLanguage = 'English';

  final List<String> _languages = ['English', 'Urdu', 'Arabic', 'French'];

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  // ─── Edit Profile ────────────────────────────────────────────────────────────
  void _showEditProfileSheet(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final user = auth.currentUser!;
    final nameCtrl = TextEditingController(text: user.fullName);
    final phoneCtrl = TextEditingController(text: user.phone);
    final formKey = GlobalKey<FormState>();
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 24, right: 24, top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Edit Profile',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                TextFormField(
                  controller: nameCtrl,
                  decoration: _inputDecoration('Full Name', Icons.person),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: _inputDecoration('Phone Number', Icons.phone),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Phone is required' : null,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: saving
                        ? null
                        : () async {
                            if (!formKey.currentState!.validate()) return;
                            setSheetState(() => saving = true);
                            await auth.updateUserProfile({
                              'fullName': nameCtrl.text.trim(),
                              'phone': phoneCtrl.text.trim(),
                            });
                            setSheetState(() => saving = false);
                            if (ctx.mounted) {
                              Navigator.pop(ctx);
                              SnackbarHelper.showSuccess(context, 'Profile updated successfully');
                            }
                          },
                    child: saving
                        ? const SizedBox(width: 22, height: 22,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                        : const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Reset Password ───────────────────────────────────────────────────────────
  Future<void> _handlePasswordReset(BuildContext context, AuthProvider auth) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Password'),
        content: Text('A password reset link will be sent to ${auth.currentUser!.email}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Send Link', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final res = await auth.sendPasswordResetEmail(auth.currentUser!.email);
    if (mounted) {
      if (res['success'] == true) {
        SnackbarHelper.showSuccess(context, 'Reset link sent! Check your email.');
      } else {
        SnackbarHelper.showError(context, res['message'] ?? 'Failed to send reset email');
      }
    }
  }

  // ─── Language Picker ──────────────────────────────────────────────────────────
  void _showLanguagePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 16),
          const Text('Select Language',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ..._languages.map((lang) => RadioListTile<String>(
                title: Text(lang),
                value: lang,
                groupValue: _selectedLanguage,
                activeColor: AppColors.primary,
                onChanged: (val) {
                  setState(() => _selectedLanguage = val!);
                  Navigator.pop(ctx);
                  SnackbarHelper.showSuccess(context, 'Language changed to $val');
                },
              )),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // ─── Logout ───────────────────────────────────────────────────────────────────
  void _handleLogout(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.logout, color: AppColors.error),
            SizedBox(width: 8),
            Text('Logout'),
          ],
        ),
        content: const Text('Are you sure you want to logout from ClaimCare?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              auth.logout();
              Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  // ─── Help / Terms / About Dialogs ────────────────────────────────────────────
  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(children: [
          Icon(Icons.help_outline, color: AppColors.primary),
          SizedBox(width: 8), Text('Help Center'),
        ]),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('📧 Email Support', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('support@claimcare.com'),
              SizedBox(height: 12),
              Text('📞 Phone Support', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('+1 (800) CLAIM-CARE\nMon–Fri, 9 AM–6 PM'),
              SizedBox(height: 12),
              Text('🌐 Online Portal', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('www.claimcare.com/support'),
              SizedBox(height: 12),
              Text('⏱ Response Time', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('We respond within 24 hours on business days.'),
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
      ),
    );
  }

  void _showTermsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(children: [
          Icon(Icons.description_outlined, color: AppColors.primary),
          SizedBox(width: 8), Text('Terms of Service'),
        ]),
        content: const SingleChildScrollView(
          child: Text(
            '1. ACCEPTANCE OF TERMS\n'
            'By using ClaimCare, you agree to these terms.\n\n'
            '2. USE OF SERVICE\n'
            'ClaimCare is intended for authorized medical claim processing. Users must not misuse the system or submit fraudulent claims.\n\n'
            '3. DATA PRIVACY\n'
            'All medical data is stored securely and only shared with authorized parties as needed for claim processing.\n\n'
            '4. ACCOUNT RESPONSIBILITY\n'
            'You are responsible for maintaining the confidentiality of your account credentials.\n\n'
            '5. MODIFICATIONS\n'
            'ClaimCare reserves the right to modify these terms at any time with reasonable notice.\n\n'
            '6. TERMINATION\n'
            'Accounts may be suspended for violations of these terms.',
            style: TextStyle(height: 1.6),
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('I Understand'))],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'ClaimCare',
      applicationVersion: 'v1.2.4',
      applicationIcon: Container(
        width: 60, height: 60,
        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(12)),
        child: const Icon(Icons.health_and_safety, color: Colors.white, size: 36),
      ),
      children: [
        const Text(
          'ClaimCare is a medical insurance claim management platform connecting patients, hospitals, and insurance providers.',
          style: TextStyle(height: 1.5),
        ),
        const SizedBox(height: 12),
        const Text('Built with Flutter & Firebase', style: TextStyle(color: AppColors.textSecondary)),
      ],
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Profile Header ──────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 6, offset: const Offset(0, 2))],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    user.fullName.substring(0, 1).toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.fullName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(user.email, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          user.role.toUpperCase(),
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary, letterSpacing: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                  onPressed: () => _showEditProfileSheet(context),
                  tooltip: 'Edit Profile',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ── Account Settings ────────────────────────────────────────────
          _sectionLabel('ACCOUNT SETTINGS'),
          _card([
            _tile(Icons.person_outline, 'Edit Profile',
                onTap: () => _showEditProfileSheet(context)),
            _divider(),
            _tile(Icons.lock_reset, 'Reset Password',
                subtitle: 'Send a reset link to your email',
                onTap: () => _handlePasswordReset(context, auth)),
          ]),
          const SizedBox(height: 24),

          const SizedBox(height: 24),

          // ── App Preferences ─────────────────────────────────────────────
          _sectionLabel('APP PREFERENCES'),
          _card([
            SwitchListTile(
              secondary: const Icon(Icons.notifications_active, color: AppColors.primary),
              title: const Text('Push Notifications', style: TextStyle(fontWeight: FontWeight.w500)),
              subtitle: Text(
                _notificationsEnabled ? 'You will receive claim updates' : 'Notifications are off',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              value: _notificationsEnabled,
              activeColor: AppColors.primary,
              onChanged: (val) {
                setState(() => _notificationsEnabled = val);
                SnackbarHelper.showSuccess(context,
                    val ? 'Notifications enabled' : 'Notifications disabled');
              },
            ),
            _divider(),
            _tile(Icons.language, 'App Language',
                trailing: Text(_selectedLanguage,
                    style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                onTap: () => _showLanguagePicker(context)),
          ]),
          const SizedBox(height: 24),

          // ── Support & Legal ─────────────────────────────────────────────
          _sectionLabel('SUPPORT & LEGAL'),
          _card([
            _tile(Icons.help_outline, 'Help Center',
                subtitle: 'Contact support or get answers',
                onTap: () => _showHelpDialog(context)),
            _divider(),
            _tile(Icons.description_outlined, 'Terms of Service',
                onTap: () => _showTermsDialog(context)),
            _divider(),
            _tile(Icons.info_outline, 'About ClaimCare',
                trailing: const Text('v1.2.4',
                    style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                onTap: () => _showAboutDialog(context)),
          ]),
          const SizedBox(height: 32),

          // ── Logout ───────────────────────────────────────────────────────
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.logout, color: AppColors.error),
              label: const Text('Logout',
                  style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold, fontSize: 16)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.error, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => _handleLogout(context, auth),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────────
  InputDecoration _inputDecoration(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      );

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(text,
            style: const TextStyle(
                fontSize: 11, fontWeight: FontWeight.bold,
                color: AppColors.textSecondary, letterSpacing: 1.2)),
      );

  Widget _card(List<Widget> children) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Column(children: children),
      );

  Widget _tile(IconData icon, String title,
      {String? subtitle, Widget? trailing, VoidCallback? onTap}) =>
      ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: subtitle != null
            ? Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary))
            : null,
        trailing: trailing ?? const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textSecondary),
        onTap: onTap,
      );

  Widget _divider() => const Divider(height: 1, indent: 56, endIndent: 16);
}
