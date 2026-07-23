import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/farm_model.dart';
import '../models/field_model.dart';
import '../providers/dashboard_provider.dart';
import '../providers/field_provider.dart';
import '../providers/report_provider.dart';
import '../routes/app_routes.dart';
import '../core/app_colors.dart';
import '../core/app_spacing.dart';
import '../widgets/app_card.dart';
import '../widgets/app_states.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/status_badge.dart';
import 'field_form_screen.dart';

class FieldListArgs {
  const FieldListArgs({required this.farm});

  final FarmModel farm;
}

class FieldListScreen extends ConsumerStatefulWidget {
  const FieldListScreen({super.key});

  @override
  ConsumerState<FieldListScreen> createState() => _FieldListScreenState();
}

class _FieldListScreenState extends ConsumerState<FieldListScreen> {
  FieldListArgs? _args;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_initialized) {
      return;
    }

    final Object? args = ModalRoute.of(context)?.settings.arguments;
    if (args is FieldListArgs) {
      _args = args;
      WidgetsBinding.instance.addPostFrameCallback((Duration _) {
        ref.read(fieldProvider.notifier).loadFieldsByFarm(args.farm.id);
      });
    }

    _initialized = true;
  }

  @override
  Widget build(BuildContext context) {
    final FieldListArgs? args = _args;
    final FieldState fieldState = ref.watch(fieldProvider);

    if (args == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Parcelles')),
        body: const Center(child: Text('Exploitation introuvable.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Parcelles - ${args.farm.name}'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).pushNamed(
            AppRoutes.fieldForm,
            arguments: FieldFormArgs(farm: args.farm),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(fieldProvider.notifier).loadFieldsByFarm(args.farm.id),
          child: _FieldListContent(
            farm: args.farm,
            state: fieldState,
          ),
        ),
      ),
    );
  }
}

class _FieldListContent extends ConsumerWidget {
  const _FieldListContent({
    required this.farm,
    required this.state,
  });

  final FarmModel farm;
  final FieldState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.isLoading && state.fields.isEmpty) {
      return const AppLoadingState(message: 'Chargement des parcelles...');
    }

    if (state.errorMessage != null && state.fields.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: <Widget>[
          AppErrorState(message: state.errorMessage!),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () {
              ref.read(fieldProvider.notifier).loadFieldsByFarm(farm.id);
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Reessayer'),
          ),
        ],
      );
    }

    if (state.fields.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: <Widget>[
          const SizedBox(height: 80),
          const AppEmptyState(
            icon: Icons.grid_view_outlined,
            title: 'Aucune parcelle',
            message:
                'Ajoutez une parcelle pour suivre vos cultures et diagnostics.',
          ),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: state.fields.length,
      separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 10),
      itemBuilder: (BuildContext context, int index) {
        return _FieldTile(
          farm: farm,
          field: state.fields[index],
        );
      },
    );
  }
}

class _FieldTile extends ConsumerWidget {
  const _FieldTile({
    required this.farm,
    required this.field,
  });

  final FarmModel farm;
  final FieldModel field;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.grid_view_outlined,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(field.name, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: <Widget>[
                    StatusBadge(
                      label: field.cropType?.isNotEmpty == true
                          ? field.cropType!
                          : 'Culture non renseignee',
                      icon: Icons.grass_outlined,
                    ),
                    StatusBadge(
                      label: field.areaHectares == null
                          ? 'Surface non renseignee'
                          : '${field.areaHectares} ha',
                      icon: Icons.square_foot_outlined,
                      color: AppColors.weather,
                    ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<_FieldAction>(
            onSelected: (_FieldAction action) {
              switch (action) {
                case _FieldAction.edit:
                  Navigator.of(context).pushNamed(
                    AppRoutes.fieldForm,
                    arguments: FieldFormArgs(farm: farm, field: field),
                  );
                  break;
                case _FieldAction.report:
                  _downloadReport(context, ref, field);
                  break;
                case _FieldAction.delete:
                  _confirmDelete(context, ref, field);
                  break;
              }
            },
            itemBuilder: (BuildContext context) {
              return const <PopupMenuEntry<_FieldAction>>[
                PopupMenuItem<_FieldAction>(
                  value: _FieldAction.edit,
                  child: ListTile(
                    leading: Icon(Icons.edit_outlined),
                    title: Text('Modifier'),
                  ),
                ),
                PopupMenuItem<_FieldAction>(
                  value: _FieldAction.report,
                  child: ListTile(
                    leading: Icon(Icons.picture_as_pdf_outlined),
                    title: Text('Rapport de parcelle'),
                  ),
                ),
                PopupMenuItem<_FieldAction>(
                  value: _FieldAction.delete,
                  child: ListTile(
                    leading: Icon(Icons.delete_outline),
                    title: Text('Supprimer'),
                  ),
                ),
              ];
            },
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    FieldModel field,
  ) async {
    final bool confirmed = await showConfirmationDialog(
      context: context,
      title: 'Supprimer parcelle',
      message: 'Supprimer ${field.name} ?',
      confirmLabel: 'Supprimer',
    );

    if (!confirmed) {
      return;
    }

    final bool success = await ref.read(fieldProvider.notifier).deleteField(field.id);
    if (success) {
      await ref.read(dashboardProvider.notifier).loadDashboard();
    }
  }

  Future<void> _downloadReport(
    BuildContext context,
    WidgetRef ref,
    FieldModel field,
  ) async {
    final bool success =
        await ref.read(reportProvider.notifier).downloadFieldReport(field.id);
    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success
            ? 'Rapport PDF ouvert.'
            : ref.read(reportProvider).errorMessage ??
                'Telechargement impossible.'),
      ),
    );
  }
}

enum _FieldAction {
  edit,
  report,
  delete,
}
