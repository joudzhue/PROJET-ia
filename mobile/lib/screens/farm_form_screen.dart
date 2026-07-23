import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/farm_model.dart';
import '../providers/farm_provider.dart';
import '../core/app_spacing.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/app_states.dart';
import '../widgets/app_text_field.dart';

class FarmFormScreen extends ConsumerStatefulWidget {
  const FarmFormScreen({super.key});

  @override
  ConsumerState<FarmFormScreen> createState() => _FarmFormScreenState();
}

class _FarmFormScreenState extends ConsumerState<FarmFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _latitudeController = TextEditingController();
  final TextEditingController _longitudeController = TextEditingController();

  FarmModel? _initialFarm;
  bool _initialized = false;

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_initialized) {
      return;
    }

    final Object? args = ModalRoute.of(context)?.settings.arguments;
    if (args is FarmModel) {
      _initialFarm = args;
      _nameController.text = args.name;
      _locationController.text = args.location ?? '';
      _latitudeController.text = args.latitude?.toString() ?? '';
      _longitudeController.text = args.longitude?.toString() ?? '';
    }

    _initialized = true;
  }

  Future<void> _submit() async {
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    final FarmModel farm = FarmModel(
      id: _initialFarm?.id ?? 0,
      name: _nameController.text.trim(),
      location: _emptyToNull(_locationController.text),
      latitude: double.tryParse(_latitudeController.text.trim()),
      longitude: double.tryParse(_longitudeController.text.trim()),
      userId: _initialFarm?.userId,
      ownerEmail: _initialFarm?.ownerEmail,
      createdAt: _initialFarm?.createdAt,
    );

    final bool success = _initialFarm == null
        ? await ref.read(farmProvider.notifier).createFarm(farm)
        : await ref.read(farmProvider.notifier).updateFarm(farm);

    if (!mounted || !success) {
      return;
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final FarmState farmState = ref.watch(farmProvider);
    final bool isEditing = _initialFarm != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Modifier exploitation' : 'Ajouter exploitation'),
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
                  title: isEditing ? 'Informations exploitation' : 'Nouvelle exploitation',
                  subtitle:
                      'Renseignez le nom, la localisation et les coordonnees GPS.',
                ),
                const SizedBox(height: AppSpacing.lg),
                AppCard(
                  child: Column(
                    children: <Widget>[
                      AppTextField(
                        controller: _nameController,
                        label: 'Nom',
                        icon: Icons.agriculture_outlined,
                        textInputAction: TextInputAction.next,
                        validator: _validateName,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField(
                        controller: _locationController,
                        label: 'Localisation',
                        icon: Icons.place_outlined,
                        textInputAction: TextInputAction.next,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppCard(
                  child: Column(
                    children: <Widget>[
                      AppTextField(
                        controller: _latitudeController,
                        label: 'Latitude',
                        icon: Icons.explore_outlined,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        textInputAction: TextInputAction.next,
                        validator: _validateOptionalNumber,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField(
                        controller: _longitudeController,
                        label: 'Longitude',
                        icon: Icons.explore_outlined,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        textInputAction: TextInputAction.done,
                        validator: _validateOptionalNumber,
                        onFieldSubmitted: (_) {
                          _submit();
                        },
                      ),
                    ],
                  ),
                ),
                if (farmState.errorMessage != null) ...<Widget>[
                  const SizedBox(height: 16),
                  AppErrorState(message: farmState.errorMessage!),
                ],
                const SizedBox(height: 24),
                AppPrimaryButton(
                  onPressed: farmState.isLoading ? null : _submit,
                  isLoading: farmState.isLoading,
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

  String? _validateOptionalNumber(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return null;
    }

    if (double.tryParse(text) == null) {
      return 'Nombre invalide';
    }

    return null;
  }

  String? _emptyToNull(String value) {
    final String trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
