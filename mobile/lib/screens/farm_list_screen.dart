import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/farm_model.dart';
import '../providers/farm_provider.dart';
import '../routes/app_routes.dart';
import '../core/app_colors.dart';
import '../core/app_spacing.dart';
import '../widgets/app_card.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_states.dart';

class FarmListScreen extends ConsumerStatefulWidget {
  const FarmListScreen({super.key});

  @override
  ConsumerState<FarmListScreen> createState() => _FarmListScreenState();
}

class _FarmListScreenState extends ConsumerState<FarmListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      ref.read(farmProvider.notifier).loadFarms();
    });
  }

  @override
  Widget build(BuildContext context) {
    final FarmState farmState = ref.watch(farmProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Exploitations'),
      ),
      drawer: const AppDrawer(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).pushNamed(AppRoutes.farmForm);
        },
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: ref.read(farmProvider.notifier).loadFarms,
          child: _FarmListContent(state: farmState),
        ),
      ),
    );
  }
}

class _FarmListContent extends ConsumerWidget {
  const _FarmListContent({required this.state});

  final FarmState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.isLoading && state.farms.isEmpty) {
      return const AppLoadingState(message: 'Chargement des exploitations...');
    }

    if (state.errorMessage != null && state.farms.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: <Widget>[
          AppErrorState(message: state.errorMessage!),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: ref.read(farmProvider.notifier).loadFarms,
            icon: const Icon(Icons.refresh),
            label: const Text('Reessayer'),
          ),
        ],
      );
    }

    if (state.farms.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: <Widget>[
          const SizedBox(height: 80),
          const AppEmptyState(
            icon: Icons.agriculture_outlined,
            title: 'Aucune exploitation',
            message: 'Ajoutez votre premiere exploitation pour demarrer.',
          ),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: state.farms.length,
      separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 10),
      itemBuilder: (BuildContext context, int index) {
        final FarmModel farm = state.farms[index];
        return _FarmTile(farm: farm);
      },
    );
  }
}

class _FarmTile extends StatelessWidget {
  const _FarmTile({required this.farm});

  final FarmModel farm;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () {
        Navigator.of(context).pushNamed(
          AppRoutes.farmDetail,
          arguments: farm.id,
        );
      },
      child: Row(
        children: <Widget>[
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.agriculture_outlined,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  farm.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: <Widget>[
                    const Icon(Icons.place_outlined, size: 16),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        farm.location?.isNotEmpty == true
                            ? farm.location!
                            : 'Lieu non renseigne',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textMuted,
                            ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}
