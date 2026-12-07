import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/validators.dart';
import '../../data/mock_data.dart';
import '../../models/user_model.dart';
import '../../providers/auth_controller.dart';
import '../../shared/widgets/widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(
      text: context.read<AuthController>().rememberedEmail ?? '');
  final _password = TextEditingController();
  late bool _remember =
      context.read<AuthController>().rememberedEmail != null;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    final auth = context.read<AuthController>();
    try {
      await auth.login(_email.text, _password.text, remember: _remember);
      if (!mounted) return;
      context.go(auth.user!.role == UserRole.operator
          ? AppRoutes.operatorHome
          : AppRoutes.home);
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  void _fillDemo(UserModel u) {
    _email.text = u.email;
    _password.text = MockData.demoPassword;
    setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<AuthController>().isBusy;
    return Scaffold(
      appBar: ecoAppBar(context, ''),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
          child: AutofillGroup(
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Welcome back', style: AppText.h1),
                  const SizedBox(height: AppSpacing.xs),
                  Text('Log in to continue your recycling journey.',
                      style: AppText.bodyMuted),
                  const SizedBox(height: AppSpacing.xxl),
                  CustomTextField(
                    label: 'Email',
                    hint: 'you@example.com',
                    controller: _email,
                    prefixIcon: Icons.mail_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    validator: Validators.email,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  CustomTextField(
                    label: 'Password',
                    hint: 'Enter your password',
                    controller: _password,
                    prefixIcon: Icons.lock_outline_rounded,
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    validator: (v) => Validators.required(v, 'Password'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      SizedBox(
                        width: 28,
                        child: Checkbox(
                          value: _remember,
                          onChanged: (v) =>
                              setState(() => _remember = v ?? false),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(() => _remember = !_remember),
                        child: Text('Remember me', style: AppText.label),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => showForgotPasswordSheet(context,
                            initialEmail: _email.text),
                        style: TextButton.styleFrom(
                            foregroundColor: AppColors.darkGreen),
                        child: Text('Forgot password?',
                            style: AppText.label
                                .copyWith(color: AppColors.darkGreen)),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    _ErrorBanner(_error!),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: 'Log In',
                    loading: busy,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Center(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text("Don't have an account? ",
                            style: AppText.bodyMuted),
                        GestureDetector(
                          onTap: () =>
                              context.pushReplacement(AppRoutes.register),
                          child: Text('Register',
                              style: AppText.label.copyWith(
                                  color: AppColors.darkGreen,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  _DemoAccounts(onPick: _fillDemo),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DemoAccounts extends StatelessWidget {
  final ValueChanged<UserModel> onPick;
  const _DemoAccounts({required this.onPick});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.softGreen,
      borderColor: AppColors.softGreen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.science_outlined,
                  size: 18, color: AppColors.darkGreen),
              const SizedBox(width: 6),
              Text('Demo accounts (Phase 1)',
                  style: AppText.label.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 4),
          Text('Tap to fill in. Password: ${MockData.demoPassword}',
              style: AppText.caption),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _DemoChip(
                  icon: Icons.person_outline_rounded,
                  title: 'Member',
                  subtitle: MockData.member.email,
                  onTap: () => onPick(MockData.member),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _DemoChip(
                  icon: Icons.local_shipping_outlined,
                  title: 'Operator',
                  subtitle: MockData.operator.email,
                  onTap: () => onPick(MockData.operator),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DemoChip extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _DemoChip(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.darkGreen, size: 22),
          const SizedBox(height: 6),
          Text(title,
              style: AppText.label.copyWith(fontWeight: FontWeight.w600)),
          Text(subtitle,
              style: AppText.caption.copyWith(fontSize: 10.5),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner(this.message);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.softDanger,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded,
              color: AppColors.danger, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(message,
                style: AppText.label.copyWith(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }
}

Future<void> showForgotPasswordSheet(BuildContext context,
    {String initialEmail = ''}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
    ),
    builder: (_) => _ForgotPasswordSheet(initialEmail: initialEmail),
  );
}

class _ForgotPasswordSheet extends StatefulWidget {
  final String initialEmail;
  const _ForgotPasswordSheet({required this.initialEmail});

  @override
  State<_ForgotPasswordSheet> createState() => _ForgotPasswordSheetState();
}

class _ForgotPasswordSheetState extends State<_ForgotPasswordSheet> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    await context.read<AuthController>().sendPasswordReset(_email.text);
    if (mounted) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<AuthController>().isBusy;
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md,
          AppSpacing.page, MediaQuery.viewInsetsOf(context).bottom + 28),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.lightBorder,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            if (_sent) ...[
              const Center(
                child: EcoIllustration(
                    size: 140, kind: IllustrationKind.success),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Check your inbox', style: AppText.h2),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'If an account exists for ${_email.text.trim()}, a reset link is on its way.',
                style: AppText.bodyMuted,
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                  label: 'Back to Log In',
                  onPressed: () => Navigator.pop(context)),
            ] else ...[
              Text('Reset password', style: AppText.h2),
              const SizedBox(height: AppSpacing.xs),
              Text("Enter your email and we'll send you a reset link.",
                  style: AppText.bodyMuted),
              const SizedBox(height: AppSpacing.xl),
              CustomTextField(
                label: 'Email',
                controller: _email,
                prefixIcon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                  label: 'Send Reset Link', loading: busy, onPressed: _send),
            ],
          ],
        ),
      ),
    );
  }
}
