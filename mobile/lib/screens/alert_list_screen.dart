import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/alert_model.dart';
import '../models/diagnosis_model.dart';
import '../models/farm_model.dart';
import '../providers/alert_provider.dart';
import '../providers/diagnosis_provider.dart';
import '../providers/farm_provider.dart';
import '../routes/app_routes.dart';
import '../widgets/alert_card.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_states.dart';
import 'field_list_screen.dart';

class AlertListScreen extends ConsumerStatefulWidget {
  const AlertListScreen({super.key});

  @override
  ConsumerState<AlertListScreen> createState() => _AlertListScreenState();
}

class _AlertListScreenState extends ConsumerState<AlertListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      ref.read(alertProvider.notifier).loadAlerts();
      ref.read(farmProvider.notifier).loadFarms();
      ref.read(diagnosisProvider.notifier).loadHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final AlertState state = ref.watch(alertProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alertes'),
        actions: <Widget>[
          TextButton.icon(
            onPressed: state.alerts.isEmpty
                ? null
                : () => ref.read(alertProvider.notifier).markAllAsRead(),
            icon: const Icon(Icons.done_all_outlined),
            label: const Text('Tout lire'),
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(alertProvider.notifier).loadAlerts(),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: <Widget>[
              if (state.isLoading) const LinearProgressIndicator(minHeight: 3),
              if (state.errorMessage != null) ...<Widget>[
                if (state.isLoading) const SizedBox(height: 12),
                AppErrorState(message: state.errorMessage!),
              ],
              if (!state.isLoading && state.alerts.isEmpty)
                const AppEmptyState(
                  icon: Icons.notifications_none_outlined,
                  title: 'Aucune alerte',
                  message: 'Les alertes intelligentes apparaitront ici.',
                )
              else
                ...state.alerts.map((AlertModel alert) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AlertCard(
                      alert: alert,
                      onMarkAsRead: () {
                        ref.read(alertProvider.notifier).markAsRead(alert.id);
                      },
                      onDelete: () {
                        ref.read(alertProvider.notifier).deleteAlert(alert.id);
                      },
                      onOpen: () {
                        _openLinkedResource(context, ref, alert);
                      },
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }

  void _openLinkedResource(
    BuildContext context,
    WidgetRef ref,
    AlertModel alert,
  ) {
    ref.read(alertProvider.notifier).markAsRead(alert.id);

    if (alert.diagnosisId != null) {
      final DiagnosisModel? diagnosis = _findDiagnosis(ref, alert.diagnosisId!);
      if (diagnosis != null) {
        Navigator.of(context).pushNamed(
          AppRoutes.diagnosisResult,
          arguments: diagnosis,
        );
        return;
      }
    }

    final FarmModel? farm = ref.read(farmProvider.notifier).findById(alert.farmId);
    if (farm == null) {
      Navigator.of(context).pushNamed(AppRoutes.farmDetail, arguments: alert.farmId);
      return;
    }

    if (alert.fieldId != null) {
      Navigator.of(context).pushNamed(
        AppRoutes.fields,
        arguments: FieldListArgs(farm: farm),
      );
      return;
    }

    Navigator.of(context).pushNamed(AppRoutes.farmDetail, arguments: farm);
  }

  DiagnosisModel? _findDiagnosis(WidgetRef ref, int id) {
    for (final DiagnosisModel diagnosis in ref.read(diagnosisProvider).history) {
      if (diagnosis.id == id) {
        return diagnosis;
      }
    }

    return null;
  }
}
