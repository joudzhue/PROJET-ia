import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'diagnosis_image_preview.dart';
import '../models/diagnosis_model.dart';
import '../models/field_model.dart';
import '../providers/auth_provider.dart';
import '../providers/diagnosis_provider.dart';
import '../providers/field_provider.dart';
import '../routes/app_routes.dart';
import '../core/app_colors.dart';
import '../core/app_spacing.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_states.dart';

class DiagnosisScreen extends ConsumerStatefulWidget {
  const DiagnosisScreen({super.key});

  @override
  ConsumerState<DiagnosisScreen> createState() => _DiagnosisScreenState();
}

class _DiagnosisScreenState extends ConsumerState<DiagnosisScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  FieldModel? _selectedField;
  XFile? _selectedImage;
  Uint8List? _selectedImageBytes;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      ref.read(fieldProvider.notifier).loadFields();
      ref.read(diagnosisProvider.notifier).loadHistory();
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? image = await _imagePicker.pickImage(
      source: source,
      imageQuality: 85,
    );

    if (image == null) {
      return;
    }

    final Uint8List? imageBytes = kIsWeb ? await image.readAsBytes() : null;

    setState(() {
      _selectedImage = image;
      _selectedImageBytes = imageBytes;
    });
  }

  Future<void> _analyze() async {
    final FieldModel? field = _selectedField;
    final XFile? image = _selectedImage;

    if (field == null || image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choisissez une parcelle et une image.')),
      );
      return;
    }

    final DiagnosisModel? result =
        await ref.read(diagnosisProvider.notifier).analyze(
              fieldId: field.id,
              imagePath: image.path,
              imageBytes: _selectedImageBytes,
              fileName: image.name,
            );

    if (!mounted || result == null) {
      return;
    }

    Navigator.of(context).pushNamed(
      AppRoutes.diagnosisResult,
      arguments: result,
    );
  }

  @override
  Widget build(BuildContext context) {
    final DiagnosisState diagnosisState = ref.watch(diagnosisProvider);
    final FieldState fieldState = ref.watch(fieldProvider);
    final List<FieldModel> fields = fieldState.fields;
    final FieldModel? selectedField = _selectedField != null &&
            fields.any((FieldModel field) => field.id == _selectedField!.id)
        ? _selectedField
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Diagnostic IA'),
      ),
      drawer: const AppDrawer(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const AppSectionTitle(
                title: 'Analyser une culture',
                subtitle:
                    'Selectionnez une parcelle et ajoutez une photo claire de la plante.',
              ),
              const SizedBox(height: AppSpacing.lg),
              AppCard(
                child: DropdownButtonFormField<FieldModel>(
                  initialValue: selectedField,
                  decoration: const InputDecoration(
                    labelText: 'Parcelle',
                    prefixIcon: Icon(Icons.grid_view_outlined),
                  ),
                  items: fields
                      .map(
                        (FieldModel field) => DropdownMenuItem<FieldModel>(
                          value: field,
                          child: Text(field.displayName),
                        ),
                      )
                      .toList(),
                  onChanged: diagnosisState.isLoading || fieldState.isLoading
                      ? null
                      : (FieldModel? value) {
                          setState(() {
                            _selectedField = value;
                          });
                        },
                ),
              ),
              if (fieldState.isLoading) ...<Widget>[
                const SizedBox(height: 12),
                const LinearProgressIndicator(minHeight: 3),
              ],
              if (fieldState.errorMessage != null) ...<Widget>[
                const SizedBox(height: 12),
                AppErrorState(message: fieldState.errorMessage!),
              ],
              if (!fieldState.isLoading && fields.isEmpty) ...<Widget>[
                const SizedBox(height: 12),
                const AppEmptyState(
                  icon: Icons.grid_view_outlined,
                  title: 'Aucune parcelle disponible',
                  message: 'Ajoutez une parcelle avant de lancer une analyse.',
                ),
              ],
              const SizedBox(height: 20),
              _ImagePreview(
                image: _selectedImage,
                imageBytes: _selectedImageBytes,
              ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: diagnosisState.isLoading
                          ? null
                          : () {
                              _pickImage(ImageSource.gallery);
                            },
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Galerie'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: diagnosisState.isLoading
                          ? null
                          : () {
                              _pickImage(ImageSource.camera);
                            },
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: const Text('Camera'),
                    ),
                  ),
                ],
              ),
              if (diagnosisState.errorMessage != null) ...<Widget>[
                const SizedBox(height: 16),
                _ErrorMessage(
                  message: diagnosisState.errorMessage!,
                  action: diagnosisState.errorMessage!.contains('backend')
                      ? TextButton(
                          onPressed: () async {
                            await ref.read(authProvider.notifier).logout();

                            if (!context.mounted) {
                              return;
                            }

                            Navigator.of(context).pushNamedAndRemoveUntil(
                              AppRoutes.login,
                              (Route<dynamic> route) => false,
                            );
                          },
                          child: const Text('Se reconnecter'),
                        )
                      : null,
                ),
              ],
              const SizedBox(height: 24),
              AppPrimaryButton(
                onPressed: diagnosisState.isLoading ? null : _analyze,
                isLoading: diagnosisState.isLoading,
                icon: Icons.auto_awesome_outlined,
                label: 'Analyser l image',
              ),
              const SizedBox(height: AppSpacing.xl),
              const AppSectionTitle(
                title: 'Historique',
                subtitle: 'Vos analyses recentes avec image et niveau de confiance.',
              ),
              const SizedBox(height: AppSpacing.md),
              _DiagnosisHistory(history: diagnosisState.history),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  const _ImagePreview({
    required this.image,
    required this.imageBytes,
  });

  final XFile? image;
  final Uint8List? imageBytes;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: image == null
              ? ColoredBox(
                  color: AppColors.primaryLight,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 48,
                        color: AppColors.primaryDark,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Aucune image selectionnee',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                )
              : buildDiagnosisImagePreview(
                  image: image!,
                  imageBytes: imageBytes,
                  fit: BoxFit.cover,
                ),
      ),
      ),
    );
  }
}

class _DiagnosisHistory extends StatelessWidget {
  const _DiagnosisHistory({required this.history});

  final List<DiagnosisModel> history;

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return const AppEmptyState(
        icon: Icons.biotech_outlined,
        title: 'Aucun diagnostic',
        message: 'Les analyses sauvegardees apparaitront ici.',
      );
    }

    return Column(
      children: history.map((DiagnosisModel diagnosis) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(
            onTap: () {
              Navigator.of(context).pushNamed(
                AppRoutes.diagnosisResult,
                arguments: diagnosis,
              );
            },
            child: Row(
              children: <Widget>[
                _DiagnosisHistoryThumbnail(
                  imageUrl: diagnosis.publicImageUrl,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        diagnosis.diseaseName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${diagnosis.confidence.toStringAsFixed(1)}% - ${diagnosis.fieldName ?? 'Parcelle ${diagnosis.fieldId ?? '-'}'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textMuted,
                            ),
                      ),
                      Text(
                        diagnosis.formattedDate,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _DiagnosisHistoryThumbnail extends StatelessWidget {
  const _DiagnosisHistoryThumbnail({required this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    if (imageUrl == null) {
      return const Icon(Icons.biotech_outlined);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Image.network(
        imageUrl!,
        width: 48,
        height: 48,
        fit: BoxFit.cover,
        errorBuilder: (
          BuildContext context,
          Object error,
          StackTrace? stackTrace,
        ) {
          return Icon(
            Icons.biotech_outlined,
            color: colorScheme.onSurfaceVariant,
          );
        },
      ),
    );
  }
}

class _ErrorMessage extends StatelessWidget {
  const _ErrorMessage({
    required this.message,
    this.action,
  });

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: colorScheme.onErrorContainer),
              ),
            ),
            if (action != null) ...<Widget>[
              const SizedBox(width: 8),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
