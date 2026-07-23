import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../core/app_spacing.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/app_states.dart';
import '../widgets/app_text_field.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _organizationController;

  @override
  void initState() {
    super.initState();
    final UserModel? user = ref.read(authProvider).user;
    _firstNameController = TextEditingController(text: user?.firstName ?? '');
    _lastNameController = TextEditingController(text: user?.lastName ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _organizationController =
        TextEditingController(text: user?.organization ?? '');
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _organizationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AuthState state = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Modifier profil')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: <Widget>[
              const AppSectionTitle(
                title: 'Informations personnelles',
                subtitle: 'Ces informations seront affichees dans votre espace.',
              ),
              const SizedBox(height: AppSpacing.lg),
              AppCard(
                child: Column(
                  children: <Widget>[
                    AppTextField(
                      controller: _firstNameController,
                      label: 'Prenom',
                      icon: Icons.person_outline,
                      validator: _required,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      controller: _lastNameController,
                      label: 'Nom',
                      icon: Icons.badge_outlined,
                      validator: _required,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      controller: _emailController,
                      label: 'Email',
                      icon: Icons.mail_outline,
                      validator: _required,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      controller: _phoneController,
                      label: 'Telephone',
                      icon: Icons.phone_outlined,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      controller: _organizationController,
                      label: 'Organisation',
                      icon: Icons.business_outlined,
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
                label: 'Enregistrer',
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

    final UserModel currentUser =
        ref.read(authProvider).user ?? UserModel(email: _emailController.text);
    final bool success = await ref.read(authProvider.notifier).updateProfile(
          UserModel(
            email: _emailController.text.trim(),
            firstName: _firstNameController.text.trim(),
            lastName: _lastNameController.text.trim(),
            phone: _phoneController.text.trim(),
            organization: _organizationController.text.trim(),
            role: currentUser.role,
            enabled: currentUser.enabled,
          ),
        );

    if (mounted && success) {
      Navigator.of(context).pop();
    }
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Champ obligatoire';
    }
    return null;
  }
}
