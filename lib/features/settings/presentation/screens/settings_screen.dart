import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:worker_ai/core/theme/app_theme.dart';
import 'package:worker_ai/core/widgets/glass_card.dart';
import 'package:worker_ai/core/providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings & Reports'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(context, 'Export Reports'),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                children: [
                  _buildSettingsTile(
                    context,
                    title: 'Export Attendance Report',
                    subtitle: 'Generate PDF or Excel for current month',
                    icon: Icons.picture_as_pdf,
                    color: AppTheme.danger,
                  ),
                  const Divider(height: 1, indent: 64),
                  _buildSettingsTile(
                    context,
                    title: 'Export Salary Slips',
                    subtitle: 'Generate bulk salary slips',
                    icon: Icons.payments,
                    color: AppTheme.success,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            _buildSectionTitle(context, 'App Configuration'),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                children: [
                  _buildSettingsTile(
                    context,
                    title: 'Business Profile',
                    subtitle: 'Update factory name, logo, address',
                    icon: Icons.business,
                    color: AppTheme.primaryBlue,
                    onTap: () => _showBusinessNameDialog(context, ref),
                  ),
                  const Divider(height: 1, indent: 64),
                  _buildSettingsTile(
                    context,
                    title: 'Security & App Lock',
                    subtitle: 'PIN, Fingerprint, Owner Face Unlock',
                    icon: Icons.security,
                    color: AppTheme.secondaryTeal,
                  ),
                  const Divider(height: 1, indent: 64),
                  _buildSettingsTile(
                    context,
                    title: 'Language',
                    subtitle: 'English',
                    icon: Icons.language,
                    color: Colors.orange,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            _buildSectionTitle(context, 'Data Management'),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                children: [
                  _buildSettingsTile(
                    context,
                    title: 'Local Backup',
                    subtitle: 'Backup database securely to device storage',
                    icon: Icons.save_alt,
                    color: Colors.indigo,
                  ),
                  const Divider(height: 1, indent: 64),
                  _buildSettingsTile(
                    context,
                    title: 'Restore Data',
                    subtitle: 'Restore from a previous local backup',
                    icon: Icons.restore,
                    color: Colors.purple,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Center(
              child: Text(
                'Worker AI v1.0.0',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _showBusinessNameDialog(BuildContext context, WidgetRef ref) {
    final currentName = ref.read(businessSettingsProvider).valueOrNull ?? 'My Business';
    final controller = TextEditingController(text: currentName);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Business Name'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Business Name',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                ref.read(businessSettingsProvider.notifier).updateBusinessName(controller.text);
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        );
      }
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
      ),
    );
  }

  Widget _buildSettingsTile(BuildContext context, {required String title, required String subtitle, required IconData icon, required Color color, VoidCallback? onTap}) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }
}
