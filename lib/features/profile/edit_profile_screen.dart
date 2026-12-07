import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_controller.dart';
import '../../shared/widgets/widgets.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final _user = context.read<AuthController>().user!;
  late final _name = TextEditingController(text: _user.fullName);
  late final _phone = TextEditingController(text: _user.phone);
  late final _address = TextEditingController(text: _user.address);

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    await context.read<AuthController>().updateProfile(
          fullName: _name.text.trim(),
          phone: _phone.text.trim(),
          address: _address.text.trim(),
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Profile updated')));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<AuthController>().isBusy;
    return Scaffold(
      appBar: ecoAppBar(context, 'Edit Profile'),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.page),
          children: [
            Center(
              child: Column(
                children: [
                  UserAvatar(user: _user, size: 88),
                  TextButton.icon(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'Profile photos upload to cloud storage in Phase 2.'),
                      ),
                    ),
                    style: TextButton.styleFrom(
                        foregroundColor: AppColors.darkGreen),
                    icon: const Icon(Icons.photo_camera_outlined, size: 18),
                    label: const Text('Change photo'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            CustomTextField(
              label: 'Full Name',
              controller: _name,
              prefixIcon: Icons.person_outline_rounded,
              validator: Validators.name,
            ),
            const SizedBox(height: AppSpacing.lg),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Email', style: AppText.label),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  initialValue: _user.email,
                  enabled: false,
                  style: AppText.bodyMuted,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.mail_outline_rounded,
                        color: AppColors.grey, size: 21),
                    fillColor: AppColors.offWhite,
                    helperText: 'Email changes require verification.',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            CustomTextField(
              label: 'Phone Number',
              controller: _phone,
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: Validators.phone,
            ),
            const SizedBox(height: AppSpacing.lg),
            CustomTextField(
              label: 'Default Collection Address',
              controller: _address,
              prefixIcon: Icons.home_outlined,
              maxLines: 3,
            ),
            const SizedBox(height: AppSpacing.xxl),
            PrimaryButton(label: 'Save Changes', loading: busy, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
