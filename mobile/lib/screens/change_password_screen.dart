import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../core/app_spacing.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/app_states.dart';
import '../widgets/app_text_field.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AuthState state = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Mot de passe')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: <Widget>[
              const AppSectionTitle(
                title: 'Securite du compte',
                subtitle: 'Choisissez un mot de passe solide.',
              ),
              const SizedBox(height: AppSpacing.lg),
              AppCard(
                child: Column(
                  children: <Widget>[
                    AppTextField(
                      controller: _currentPasswordController,
                      label: 'Mot de passe actuel',
                      icon: Icons.lock_outline,
                      obscureText: true,
                      validator: _passwordValidator,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      controller: _newPasswordController,
                      label: 'Nouveau mot de passe',
                      icon: Icons.lock_reset_outlined,
                      obscureText: true,
                      validator: _passwordValidator,
                    ),
                  ],
                ),
              ),
              if (state.errorMessage != null) ...<Widget>[
                const SizedBox(height: 12),
                AppErrorState(message: state.errorMessage!),
              ],
              const SizedBox(height: 18),
              AppPrimaryButton(
                onPressed: state.isLoading ? null : _save,
                isLoading: state.isLoading,
                icon: Icons.save_outlined,
                label: 'Changer',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final bool success = await ref.read(authProvider.notifier).changePassword(
          currentPassword: _currentPasswordController.text,
          newPassword: _newPasswordController.text,
        );

    if (mounted && success) {
      Navigator.of(context).pop();
    }
  }

  String? _passwordValidator(String? value) {
    if (value == null || value.length < 8) {
      return '8 caracteres minimum';
    }
    return null;
  }
}
