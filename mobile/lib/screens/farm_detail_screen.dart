import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/farm_model.dart';
import '../providers/farm_provider.dart';
import '../routes/app_routes.dart';
import '../core/app_colors.dart';
import '../core/app_spacing.dart';
import '../widgets/app_card.dart';
import '../widgets/app_states.dart';
import '../widgets/confirmation_dialog.dart';
import 'field_list_screen.dart';

class FarmDetailScreen extends ConsumerStatefulWidget {
  const FarmDetailScreen({super.key});

  @override
  ConsumerState<FarmDetailScreen> createState() => _FarmDetailScreenState();
}

class _FarmDetailScreenState extends ConsumerState<FarmDetailScreen> {
  int? _requestedFarmId;

  @override
  Widget build(BuildContext context) {
    final int? farmId = _farmIdFromRoute(context);
    if (farmId != null && _requestedFarmId != farmId) {
      _requestedFarmId = farmId;
      WidgetsBinding.instance.addPostFrameCallback((Duration _) {
        if (ref.read(farmProvider.notifier).findById(farmId) == null) {
          ref.read(farmProvider.notifier).loadFarmById(farmId);
        }
      });
    }

    final FarmModel? farm =
        farmId == null ? null : ref.watch(farmProvider.notifier).findById(farmId);
    final FarmState farmState = ref.watch(farmProvider);

    if (farm == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Exploitation')),
        body: Center(
          child: farmState.isLoading
              ? const CircularProgressIndicator()
              : const AppEmptyState(
                  icon: Icons.search_off_outlined,
                  title: 'Exploitation introuvable',
                  message: 'Cette exploitation n est plus disponible.',
                ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(farm.name),
        actions: <Widget>[
          IconButton(
            tooltip: 'Modifier',
            onPressed: () {
              Navigator.of(context).pushNamed(
                AppRoutes.farmForm,
                arguments: farm,
              );
            },
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Supprimer',
            onPressed: farmState.isLoading
                ? null
                : () {
                    _confirmDelete(context, ref, farm);
                  },
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            AppCard(
              backgroundColor: AppColors.primaryLight,
              borderColor: AppColors.primary.withValues(alpha: 0.18),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.agriculture_outlined,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          farm.name,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          farm.location?.isNotEmpty == true
                              ? farm.location!
                              : 'Localisation non renseignee',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _InfoTile(
              icon: Icons.agriculture_outlined,
              label: 'Nom',
              value: farm.name,
            ),
            _InfoTile(
              icon: Icons.place_outlined,
              label: 'Localisation',
              value: farm.location?.isNotEmpty == true ? farm.location! : 'Non renseignee',
            ),
            _InfoTile(
              icon: Icons.explore_outlined,
              label: 'Coordonnees',
              value: _coordinates(farm),
            ),
            _InfoTile(
              icon: Icons.person_outline,
              label: 'Proprietaire',
              value: farm.ownerEmail ?? 'Non renseigne',
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).pushNamed(
                  AppRoutes.fields,
                  arguments: FieldListArgs(farm: farm),
                );
              },
              icon: const Icon(Icons.grid_view_outlined),
              label: const Text('Gerer les parcelles'),
            ),
            if (farmState.errorMessage != null) ...<Widget>[
              const SizedBox(height: 16),
              AppErrorState(message: farmState.errorMessage!),
            ],
          ],
        ),
      ),
    );
  }

  int? _farmIdFromRoute(BuildContext context) {
    final Object? args = ModalRoute.of(context)?.settings.arguments;
    if (args is int) {
      return args;
    }

    if (args is FarmModel) {
      return args.id;
    }

    return null;
  }

  String _coordinates(FarmModel farm) {
    if (farm.latitude == null && farm.longitude == null) {
      return 'Non renseignees';
    }

    return '${farm.latitude ?? '-'}, ${farm.longitude ?? '-'}';
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    FarmModel farm,
  ) async {
    final bool confirmed = await showConfirmationDialog(
      context: context,
      title: 'Supprimer exploitation',
      message: 'Supprimer ${farm.name} ?',
      confirmLabel: 'Supprimer',
    );

    if (!confirmed) {
      return;
    }

    final bool success = await ref.read(farmProvider.notifier).deleteFarm(farm.id);

    if (!context.mounted || !success) {
      return;
    }

    Navigator.of(context).pop();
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
