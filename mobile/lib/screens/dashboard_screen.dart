import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/alert_model.dart';
import '../models/dashboard_summary_model.dart';
import '../models/diagnosis_model.dart';
import '../providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';
import '../routes/app_routes.dart';
import '../core/app_colors.dart';
import '../core/app_spacing.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_card.dart';
import '../widgets/app_states.dart';
import '../widgets/stat_card.dart';
import '../widgets/weather_card.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      ref.read(dashboardProvider.notifier).loadDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    final DashboardState dashboardState = ref.watch(dashboardProvider);
    final AuthState authState = ref.watch(authProvider);
    final DashboardSummaryModel summary =
        dashboardState.summary ?? DashboardSummaryModel.empty();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Alertes',
            onPressed: () {
              Navigator.of(context).pushNamed(AppRoutes.alerts);
            },
            icon: _AlertBadge(count: summary.unreadAlertCount),
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(dashboardProvider.notifier).loadDashboard(
                farmId: summary.selectedFarmId,
              ),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _DashboardHeader(
                  userName: authState.user?.displayName ?? 'Agriculteur',
                ),
                if (dashboardState.errorMessage != null) ...<Widget>[
                  const SizedBox(height: 16),
                  AppErrorState(message: dashboardState.errorMessage!),
                ],
                const SizedBox(height: 20),
                if (dashboardState.isLoading)
                  const LinearProgressIndicator(minHeight: 3),
                if (dashboardState.isLoading) const SizedBox(height: 12),
                _MetricGrid(summary: summary),
                const SizedBox(height: 16),
                WeatherCard(
                  farms: summary.farms,
                  selectedFarmId: summary.selectedFarmId,
                  initialWeather: summary.latestWeather,
                  onFarmChanged: (int farmId) {
                    ref.read(dashboardProvider.notifier).selectWeatherFarm(farmId);
                  },
                ),
                const SizedBox(height: 16),
                _ResponsiveAnalytics(summary: summary),
                const SizedBox(height: 16),
                _LatestSections(summary: summary),
                const SizedBox(height: 24),
                _DashboardActions(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.userName});

  final String userName;

  @override
  Widget build(BuildContext context) {
    final int hour = DateTime.now().hour;
    final String greeting = hour < 12
        ? 'Bonjour'
        : hour < 18
            ? 'Bon apres-midi'
            : 'Bonsoir';

    return AppCard(
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('$greeting, $userName',
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Vue analytique de vos exploitations, risques et diagnostics.',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.insights_outlined,
              color: AppColors.primaryDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.summary});

  final DashboardSummaryModel summary;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= 900;
        final bool medium = constraints.maxWidth >= 620;
        return GridView.count(
          crossAxisCount: wide ? 4 : medium ? 2 : 1,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: wide ? 1.8 : 3.2,
          children: <Widget>[
            StatCard(
              icon: Icons.agriculture_outlined,
              label: 'Exploitations',
              value: summary.farmCount.toString(),
            ),
            StatCard(
              icon: Icons.grid_view_outlined,
              label: 'Parcelles',
              value: summary.fieldCount.toString(),
            ),
            StatCard(
              icon: Icons.straighten_outlined,
              label: 'Surface totale',
              value: '${summary.totalSurfaceHectares.toStringAsFixed(1)} ha',
              color: AppColors.weather,
            ),
            StatCard(
              icon: Icons.biotech_outlined,
              label: 'Diagnostics',
              value: summary.diagnosisCount.toString(),
              color: AppColors.warning,
            ),
          ],
        );
      },
    );
  }
}

class _ResponsiveAnalytics extends StatelessWidget {
  const _ResponsiveAnalytics({required this.summary});

  final DashboardSummaryModel summary;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= 900;
        final List<Widget> panels = <Widget>[
          _ChartPanel(
            title: 'Diagnostics par mois',
            child: _MonthlyDiagnosisChart(items: summary.diagnosesByMonth),
          ),
          _ChartPanel(
            title: 'Sain / malade',
            child: _HealthPieChart(
              healthy: summary.healthyDiagnosisCount,
              sick: summary.sickDiagnosisCount,
            ),
          ),
          _ChartPanel(
            title: 'Maladies frequentes',
            child: _DiseaseRanking(items: summary.mostFrequentDiseases),
          ),
        ];

        if (!wide) {
          return Column(
            children: panels
                .map((Widget panel) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: panel,
                    ))
                .toList(),
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: panels
              .map((Widget panel) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: panel,
                    ),
                  ))
              .toList(),
        );
      },
    );
  }
}

class _ChartPanel extends StatelessWidget {
  const _ChartPanel({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Padding(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 12),
            SizedBox(height: 220, child: child),
          ],
        ),
      ),
    );
  }
}

class _MonthlyDiagnosisChart extends StatelessWidget {
  const _MonthlyDiagnosisChart({required this.items});

  final List<MonthlyDiagnosisStatModel> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const _EmptyPanelText('Aucun diagnostic mensuel.');
    }

    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final double maxY = items
        .map((MonthlyDiagnosisStatModel item) => item.count)
        .fold<int>(0, (int previous, int value) => value > previous ? value : previous)
        .toDouble();

    return BarChart(
      BarChartData(
        maxY: maxY + 1,
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (double value, TitleMeta meta) {
                final int index = value.toInt();
                if (index < 0 || index >= items.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    items[index].shortLabel,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: List<BarChartGroupData>.generate(items.length, (int index) {
          return BarChartGroupData(
            x: index,
            barRods: <BarChartRodData>[
              BarChartRodData(
                toY: items[index].count.toDouble(),
                color: colorScheme.primary,
                width: 18,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _HealthPieChart extends StatelessWidget {
  const _HealthPieChart({
    required this.healthy,
    required this.sick,
  });

  final int healthy;
  final int sick;

  @override
  Widget build(BuildContext context) {
    if (healthy + sick == 0) {
      return const _EmptyPanelText('Aucun diagnostic.');
    }

    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: <Widget>[
        Expanded(
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 42,
              sections: <PieChartSectionData>[
                PieChartSectionData(
                  value: healthy.toDouble(),
                  title: healthy.toString(),
                  color: colorScheme.primary,
                  radius: 58,
                ),
                PieChartSectionData(
                  value: sick.toDouble(),
                  title: sick.toString(),
                  color: colorScheme.error,
                  radius: 58,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          children: <Widget>[
            _LegendDot(color: colorScheme.primary, label: 'Sains'),
            _LegendDot(color: colorScheme.error, label: 'Malades'),
          ],
        ),
      ],
    );
  }
}

class _DiseaseRanking extends StatelessWidget {
  const _DiseaseRanking({required this.items});

  final List<DiseaseStatModel> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const _EmptyPanelText('Aucune maladie detectee.');
    }

    final int maxCount = items.first.count == 0 ? 1 : items.first.count;
    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (BuildContext context, int index) {
        return const SizedBox(height: 10);
      },
      itemBuilder: (BuildContext context, int index) {
        final DiseaseStatModel item = items[index];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    item.diseaseName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                Text(item.count.toString()),
              ],
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: item.count / maxCount,
              minHeight: 6,
              borderRadius: BorderRadius.circular(8),
            ),
          ],
        );
      },
    );
  }
}

class _LatestSections extends StatelessWidget {
  const _LatestSections({required this.summary});

  final DashboardSummaryModel summary;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= 820;
        final Widget alerts = _LatestList<AlertModel>(
          title: 'Dernieres alertes',
          items: summary.latestAlerts,
          emptyText: 'Aucune alerte.',
          itemBuilder: (BuildContext context, AlertModel alert) {
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(alert.isCritical
                  ? Icons.warning_amber_outlined
                  : Icons.notifications_outlined),
              title: Text(alert.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(alert.farmName),
              trailing: alert.isRead ? null : const Icon(Icons.circle, size: 10),
            );
          },
        );
        final Widget diagnoses = _LatestList<DiagnosisModel>(
          title: 'Dernieres analyses',
          items: summary.latestDiagnoses,
          emptyText: 'Aucune analyse.',
          itemBuilder: (BuildContext context, DiagnosisModel diagnosis) {
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.biotech_outlined),
              title: Text(
                diagnosis.diseaseName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                '${diagnosis.confidence.toStringAsFixed(1)}% - ${diagnosis.fieldName ?? 'Parcelle'}',
              ),
            );
          },
        );

        if (!wide) {
          return Column(
            children: <Widget>[
              alerts,
              const SizedBox(height: 12),
              diagnoses,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(child: alerts),
            const SizedBox(width: 12),
            Expanded(child: diagnoses),
          ],
        );
      },
    );
  }
}

class _LatestList<T> extends StatelessWidget {
  const _LatestList({
    required this.title,
    required this.items,
    required this.emptyText,
    required this.itemBuilder,
  });

  final String title;
  final List<T> items;
  final String emptyText;
  final Widget Function(BuildContext context, T item) itemBuilder;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Padding(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            if (items.isEmpty)
              Text(emptyText)
            else
              ...items.map((T item) => itemBuilder(context, item)),
          ],
        ),
      ),
    );
  }
}

class _DashboardActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        FilledButton.icon(
          onPressed: () {
            Navigator.of(context).pushNamed(AppRoutes.farmForm);
          },
          icon: const Icon(Icons.add_business_outlined),
          label: const Text('Ajouter exploitation'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).pushNamed(AppRoutes.map);
          },
          icon: const Icon(Icons.map_outlined),
          label: const Text('Carte'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).pushNamed(AppRoutes.diagnosis);
          },
          icon: const Icon(Icons.auto_awesome_outlined),
          label: const Text('Diagnostic IA'),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
  }
}

class _EmptyPanelText extends StatelessWidget {
  const _EmptyPanelText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
  }
}

class _AlertBadge extends StatelessWidget {
  const _AlertBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) {
      return const Icon(Icons.notifications_outlined);
    }

    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        const Icon(Icons.notifications_outlined),
        Positioned(
          right: -8,
          top: -8,
          child: Container(
            constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
            padding: const EdgeInsets.symmetric(horizontal: 5),
            decoration: BoxDecoration(
              color: colorScheme.error,
              borderRadius: BorderRadius.circular(9),
            ),
            alignment: Alignment.center,
            child: Text(
              count > 9 ? '9+' : count.toString(),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colorScheme.onError,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
        ),
      ],
    );
  }
}
