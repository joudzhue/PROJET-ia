import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../routes/app_routes.dart';
import '../core/app_colors.dart';
import '../core/app_radius.dart';
import '../core/app_spacing.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AuthState authState = ref.watch(authProvider);
    final String currentRoute = ModalRoute.of(context)?.settings.name ?? '';

    return Drawer(
      child: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: const Icon(
                      Icons.eco_outlined,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'FarmMind AI',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        Text(
                          authState.user?.displayName ?? 'Tableau de bord',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.textMuted,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.sm),
            _DrawerItem(
              icon: Icons.dashboard_outlined,
              label: 'Dashboard',
              route: AppRoutes.dashboard,
              active: currentRoute == AppRoutes.dashboard,
              replaceAll: true,
            ),
            _DrawerItem(
              icon: Icons.person_outline,
              label: 'Profil',
              route: AppRoutes.profile,
              active: currentRoute == AppRoutes.profile,
            ),
            _DrawerItem(
              icon: Icons.notifications_outlined,
              label: 'Alertes',
              route: AppRoutes.alerts,
              active: currentRoute == AppRoutes.alerts,
            ),
            _DrawerItem(
              icon: Icons.agriculture_outlined,
              label: 'Exploitations',
              route: AppRoutes.farms,
              active: currentRoute == AppRoutes.farms,
            ),
            _DrawerItem(
              icon: Icons.map_outlined,
              label: 'Carte',
              route: AppRoutes.map,
              active: currentRoute == AppRoutes.map,
            ),
            const Spacer(),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.logout_outlined),
              title: const Text('Deconnexion'),
              onTap: () async {
                await ref.read(authProvider.notifier).logout();

                if (!context.mounted) {
                  return;
                }

                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.login,
                  (Route<dynamic> route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.active,
    this.replaceAll = false,
  });

  final IconData icon;
  final String label;
  final String route;
  final bool active;
  final bool replaceAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        selected: active,
        selectedColor: AppColors.primaryDark,
        selectedTileColor: AppColors.primaryLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        onTap: () {
          if (replaceAll) {
            Navigator.of(context).pushNamedAndRemoveUntil(
              route,
              (Route<dynamic> route) => false,
            );
            return;
          }

          Navigator.of(context).pop();
          Navigator.of(context).pushNamed(route);
        },
      ),
    );
  }
}
