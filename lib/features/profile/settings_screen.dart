import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../shared/widgets/widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _push = true;
  bool _reminders = true;
  bool _email = false;
  bool _location = true;
  String _language = 'English';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ecoAppBar(context, 'Settings'),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.page),
        children: [
          _Group(title: 'Notifications', children: [
            _Switch(
              icon: Icons.notifications_active_outlined,
              label: 'Push notifications',
              subtitle: 'Status updates and points credited',
              value: _push,
              onChanged: (v) => setState(() => _push = v),
            ),
            _Switch(
              icon: Icons.alarm_outlined,
              label: 'Pickup reminders',
              subtitle: 'A reminder the evening before',
              value: _reminders,
              onChanged: (v) => setState(() => _reminders = v),
            ),
            _Switch(
              icon: Icons.mail_outline_rounded,
              label: 'Email updates',
              subtitle: 'Monthly impact summary',
              value: _email,
              onChanged: (v) => setState(() => _email = v),
            ),
          ]),
          const SizedBox(height: AppSpacing.lg),
          _Group(title: 'Preferences', children: [
            _Switch(
              icon: Icons.my_location_rounded,
              label: 'Use my location',
              subtitle: 'Find nearby centres and fill addresses',
              value: _location,
              onChanged: (v) => setState(() => _location = v),
            ),
            ListTile(
              leading: const Icon(Icons.translate_rounded,
                  color: AppColors.darkGreen),
              title: Text('Language', style: AppText.label),
              trailing: DropdownButton<String>(
                value: _language,
                underline: const SizedBox(),
                style: AppText.label,
                items: const [
                  DropdownMenuItem(value: 'English', child: Text('English')),
                  DropdownMenuItem(
                      value: 'Bahasa Melayu', child: Text('Bahasa Melayu')),
                ],
                onChanged: (v) => setState(() => _language = v!),
              ),
            ),
          ]),
          const SizedBox(height: AppSpacing.lg),
          _Group(title: 'About', children: [
            ListTile(
              leading: const Icon(Icons.info_outline_rounded,
                  color: AppColors.darkGreen),
              title: Text('About EcoCollect', style: AppText.label),
              trailing: const Icon(Icons.chevron_right_rounded,
                  color: AppColors.grey),
              onTap: () => showAboutDialog(
                context: context,
                applicationName: AppConstants.appName,
                applicationVersion: '1.0.0 · Phase 1 prototype',
                applicationIcon: const EcoLogo(size: 40, showWordmark: false),
                children: [
                  Text(AppConstants.fullTitle, style: AppText.body),
                  const SizedBox(height: 8),
                  Text(AppConstants.tagline, style: AppText.bodyMuted),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.shield_outlined,
                  color: AppColors.darkGreen),
              title: Text('Privacy policy', style: AppText.label),
              trailing: const Icon(Icons.chevron_right_rounded,
                  color: AppColors.grey),
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Privacy policy coming soon.')),
              ),
            ),
          ]),
          const SizedBox(height: AppSpacing.xl),
          Text('Version 1.0.0 (Phase 1)',
              style: AppText.caption, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Group({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: AppSpacing.sm),
          child: Text(title, style: AppText.caption),
        ),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _Switch extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _Switch({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      secondary: Icon(icon, color: AppColors.darkGreen),
      title: Text(label, style: AppText.label),
      subtitle: Text(subtitle, style: AppText.caption),
      value: value,
      onChanged: onChanged,
    );
  }
}
