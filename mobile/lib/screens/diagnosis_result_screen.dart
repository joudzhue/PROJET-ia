import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/diagnosis_model.dart';
import '../providers/report_provider.dart';
import '../core/app_colors.dart';
import '../core/app_spacing.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/app_states.dart';
import '../widgets/status_badge.dart';

class DiagnosisResultScreen extends ConsumerWidget {
  const DiagnosisResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DiagnosisModel? diagnosis =
        ModalRoute.of(context)?.settings.arguments as DiagnosisModel?;

    if (diagnosis == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Resultat')),
        body: const Center(
          child: AppEmptyState(
            icon: Icons.biotech_outlined,
            title: 'Aucun resultat',
            message: 'Lancez une analyse pour consulter le diagnostic.',
          ),
        ),
      );
    }

    final ReportState reportState = ref.watch(reportProvider);
    final Color confidenceColor = diagnosis.confidence >= 85
        ? AppColors.critical
        : diagnosis.confidence >= 60
            ? AppColors.warning
            : AppColors.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resultat IA'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            _DiagnosisImage(imageUrl: diagnosis.publicImageUrl),
            if (diagnosis.publicImageUrl != null) const SizedBox(height: 16),
            AppCard(
              backgroundColor: confidenceColor.withValues(alpha: 0.08),
              borderColor: confidenceColor.withValues(alpha: 0.22),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      diagnosis.diseaseName,
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: AppColors.text,
                                fontWeight: FontWeight.w800,
                              ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    StatusBadge(
                      label:
                          'Confiance ${diagnosis.confidence.toStringAsFixed(1)}%',
                      icon: Icons.verified_outlined,
                      color: confidenceColor,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      diagnosis.formattedDate,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
            ),
            const SizedBox(height: 16),
            _ResultSection(
              icon: Icons.description_outlined,
              title: 'Description',
              value: diagnosis.description,
            ),
            _ResultSection(
              icon: Icons.medical_services_outlined,
              title: 'Traitement',
              value: diagnosis.treatment,
            ),
            _ResultSection(
              icon: Icons.grid_view_outlined,
              title: 'Parcelle',
              value: diagnosis.fieldName ??
                  'Parcelle #${diagnosis.fieldId ?? '-'}',
            ),
            const SizedBox(height: 4),
            AppPrimaryButton(
              onPressed: reportState.isLoading
                  ? null
                  : () async {
                      final bool success = await ref
                          .read(reportProvider.notifier)
                          .downloadDiagnosisReport(diagnosis.id);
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
                    },
              isLoading: reportState.isLoading,
              icon: Icons.picture_as_pdf_outlined,
              label: 'Telecharger le rapport',
            ),
          ],
        ),
      ),
    );
  }
}

class _DiagnosisImage extends StatelessWidget {
  const _DiagnosisImage({required this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null) {
      return const SizedBox.shrink();
    }

    return AppCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: <Widget>[
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                loadingBuilder: (
                  BuildContext context,
                  Widget child,
                  ImageChunkEvent? loadingProgress,
                ) {
                  if (loadingProgress == null) {
                    return child;
                  }

                  return const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  );
                },
                errorBuilder: (
                  BuildContext context,
                  Object error,
                  StackTrace? stackTrace,
                ) {
                  return Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: AppColors.textMuted,
                      size: 42,
                    ),
                  );
                },
              ),
            ),
            Positioned(
              left: 12,
              bottom: 12,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.image_outlined,
                        size: 18,
                        color: AppColors.text,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Image analysee',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.text,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultSection extends StatelessWidget {
  const _ResultSection({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(icon),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(value),
                  ],
                ),
              ),
            ],
          ),
      ),
    );
  }
}
