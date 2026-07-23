import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/farm_model.dart';
import '../models/field_model.dart';
import '../providers/dashboard_provider.dart';
import '../providers/field_provider.dart';
import '../core/app_spacing.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/app_states.dart';
import '../widgets/app_text_field.dart';

class FieldFormArgs {
  const FieldFormArgs({
    required this.farm,
    this.field,
  });

  final FarmModel farm;
  final FieldModel? field;
}

class FieldFormScreen extends ConsumerStatefulWidget {
  const FieldFormScreen({super.key});

  @override
  ConsumerState<FieldFormScreen> createState() => _FieldFormScreenState();
}

class _FieldFormScreenState extends ConsumerState<FieldFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _areaController = TextEditingController();
  final TextEditingController _cropTypeController = TextEditingController();

  FieldFormArgs? _args;
  bool _initialized = false;

  @override
  void dispose() {
    _nameController.dispose();
    _areaController.dispose();
    _cropTypeController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_initialized) {
      return;
    }

    final Object? args = ModalRoute.of(context)?.settings.arguments;
    if (args is FieldFormArgs) {
      _args = args;
      final FieldModel? field = args.field;
      if (field != null) {
        _nameController.text = field.name;
        _areaController.text = field.areaHectares?.toString() ?? '';
        _cropTypeController.text = field.cropType ?? '';
      }
    }

    _initialized = true;
  }

  Future<void> _submit() async {
    final FieldFormArgs? args = _args;
    final FormState? form = _formKey.currentState;
    if (args == null || form == null || !form.validate()) {
      return;
    }

    final FieldModel field = FieldModel(
      id: args.field?.id ?? 0,
      name: _nameController.text.trim(),
      areaHectares: double.tryParse(_areaController.text.trim()),
      cropType: _emptyToNull(_cropTypeController.text),
      createdAt: args.field?.createdAt,
      farmId: args.farm.id,
      farmName: args.farm.name,
    );

    final bool success = args.field == null
        ? await ref.read(fieldProvider.notifier).createField(
              farmId: args.farm.id,
              field: field,
            )
        : await ref.read(fieldProvider.notifier).updateField(field);

    if (!mounted || !success) {
      return;
    }

    await ref.read(dashboardProvider.notifier).loadDashboard();

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final FieldFormArgs? args = _args;
    final FieldState fieldState = ref.watch(fieldProvider);
    final bool isEditing = args?.field != null;

    if (args == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Parcelle')),
        body: const Center(child: Text('Exploitation introuvable.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Modifier parcelle' : 'Ajouter parcelle'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AppSectionTitle(
                  title: isEditing ? 'Modifier la parcelle' : 'Nouvelle parcelle',
                  subtitle: args.farm.name,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppCard(
                  child: Column(
                    children: <Widget>[
                      AppTextField(
                        controller: _nameController,
                        label: 'Nom de la parcelle',
                        icon: Icons.grid_view_outlined,
                        textInputAction: TextInputAction.next,
                        validator: _validateName,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextFormField(
                        controller: _areaController,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Surface en hectares',
                          prefixIcon: Icon(Icons.square_foot_outlined),
                        ),
                        validator: _validateOptionalPositiveNumber,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField(
                        controller: _cropTypeController,
                        label: 'Culture',
                        icon: Icons.grass_outlined,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) {
                          _submit();
                        },
                      ),
                    ],
                  ),
                ),
                if (fieldState.errorMessage != null) ...<Widget>[
                  const SizedBox(height: 16),
                  AppErrorState(message: fieldState.errorMessage!),
                ],
                const SizedBox(height: 24),
                AppPrimaryButton(
                  onPressed: fieldState.isLoading ? null : _submit,
                  isLoading: fieldState.isLoading,
                  icon: Icons.save_outlined,
                  label: isEditing ? 'Enregistrer' : 'Ajouter',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _validateName(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return 'Nom requis';
    }

    return null;
  }

  String? _validateOptionalPositiveNumber(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return null;
    }

    final double? number = double.tryParse(text);
    if (number == null || number <= 0) {
      return 'Surface invalide';
    }

    return null;
  }

  String? _emptyToNull(String value) {
    final String trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
