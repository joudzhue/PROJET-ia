import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../routes/app_routes.dart';
import '../core/app_colors.dart';
import '../core/app_spacing.dart';
import '../widgets/app_card.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_states.dart';
import '../widgets/status_badge.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AuthState state = ref.watch(authProvider);
    final UserModel? user = state.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Modifier',
            onPressed: user == null
                ? null
                : () => Navigator.of(context).pushNamed(AppRoutes.editProfile),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            if (state.isLoading) const LinearProgressIndicator(minHeight: 3),
            if (user == null)
              const AppEmptyState(
                icon: Icons.person_off_outlined,
                title: 'Profil indisponible',
                message: 'Reconnectez-vous pour afficher votre profil.',
              )
            else ...<Widget>[
              _ProfileHeader(user: user),
              const SizedBox(height: 16),
              _InfoTile(
                icon: Icons.mail_outline,
                label: 'Email',
                value: user.email,
              ),
              _InfoTile(
                icon: Icons.phone_outlined,
                label: 'Telephone',
                value: user.phone?.isNotEmpty == true
                    ? user.phone!
                    : 'Non renseigne',
              ),
              _InfoTile(
                icon: Icons.business_outlined,
                label: 'Organisation',
                value: user.organization?.isNotEmpty == true
                    ? user.organization!
                    : 'Non renseignee',
              ),
              _InfoTile(
                icon: Icons.verified_user_outlined,
                label: 'Role',
                value: user.role ?? 'FARMER',
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).pushNamed(AppRoutes.changePassword);
                },
                icon: const Icon(Icons.lock_reset_outlined),
                label: const Text('Changer le mot de passe'),
              ),
              if (user.isAdmin) ...<Widget>[
                const SizedBox(height: 12),
                _AdminAccessPanel(),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      backgroundColor: AppColors.primaryLight,
      borderColor: AppColors.primary.withValues(alpha: 0.18),
      child: Row(
        children: <Widget>[
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(
              Icons.person_outline,
              color: Colors.white,
              size: 36,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  user.displayName,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: <Widget>[
                    StatusBadge(
                      label: user.role ?? 'FARMER',
                      icon: Icons.verified_user_outlined,
                    ),
                    StatusBadge(
                      label: user.enabled ? 'Compte actif' : 'Compte desactive',
                      icon: user.enabled
                          ? Icons.check_circle_outline
                          : Icons.block_outlined,
                      color: user.enabled ? AppColors.success : AppColors.critical,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminAccessPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Endpoints admin disponibles dans Swagger.'),
          ),
        );
      },
      child: const ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(Icons.admin_panel_settings_outlined),
        title: Text('Acces admin'),
        subtitle: Text('Gestion utilisateurs disponible cote API.'),
        trailing: Icon(Icons.chevron_right),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon),
          title: Text(label),
          subtitle: Text(value),
        ),
      ),
    );
  }
}
