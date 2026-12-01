import 'package:flutter/material.dart';
import '../models/child_profile_model.dart';
import '../services/child_service.dart';
import '../theme/app_theme.dart';
import '../widgets/child_avatar_widget.dart';

/// Pantalla de creación y actualización de perfil infantil (7 a 12 años) (`Spec 002`).
class ChildProfileFormScreen extends StatefulWidget {
  final ChildProfileModel? existingChild;
  final ChildService? childService;

  const ChildProfileFormScreen({
    super.key,
    this.existingChild,
    this.childService,
  });

  @override
  State<ChildProfileFormScreen> createState() => _ChildProfileFormScreenState();
}

class _ChildProfileFormScreenState extends State<ChildProfileFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _apellidoCtrl = TextEditingController();

  late final ChildService _childService = widget.childService ?? ChildService();

  DateTime? _selectedBirthDate;
  int? _calculatedAge;
  String _selectedGender = ChildProfileModel.allowedGenders.first;
  String _selectedAvatar = ChildAvatarCatalog.options.first.id;
  bool _isSaving = false;

  bool get _isEditing => widget.existingChild != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingChild;
    if (existing != null) {
      _nombreCtrl.text = existing.nombre;
      _apellidoCtrl.text = existing.apellido;
      _selectedGender = ChildProfileModel.allowedGenders.contains(existing.sexo)
          ? existing.sexo
          : ChildProfileModel.allowedGenders.first;
      _selectedAvatar = ChildAvatarCatalog.isValid(existing.avatar)
          ? existing.avatar
          : ChildAvatarCatalog.options.first.id;
      final parsedDate = DateTime.tryParse(existing.fechaNacimiento);
      if (parsedDate != null) {
        _selectedBirthDate = parsedDate;
        _calculatedAge = ChildProfileModel.calculateAge(parsedDate);
      } else {
        _calculatedAge = existing.edad;
      }
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _apellidoCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final initialDate = _selectedBirthDate ??
        DateTime(now.year - 9, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year - 18, 1, 1),
      lastDate: now,
      helpText: 'Selecciona la fecha de nacimiento (7 a 12 años)',
    );

    if (picked == null || !mounted) return;
    setState(() {
      _selectedBirthDate = picked;
      _calculatedAge = ChildProfileModel.calculateAge(picked);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedBirthDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleccione la fecha de nacimiento.')),
      );
      return;
    }

    final age = ChildProfileModel.calculateAge(_selectedBirthDate!);
    if (!ChildProfileModel.isValidAge(age)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El niño debe tener entre 7 y 12 años de edad.'),
        ),
      );
      return;
    }

    if (!ChildProfileModel.isValidAvatar(_selectedAvatar)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona un avatar infantil válido.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final saved = _isEditing
          ? await _childService.updateChild(
              existing: widget.existingChild!,
              nombre: _nombreCtrl.text,
              apellido: _apellidoCtrl.text,
              birthDate: _selectedBirthDate!,
              sexo: _selectedGender,
              avatar: _selectedAvatar,
            )
          : await _childService.createChild(
              nombre: _nombreCtrl.text,
              apellido: _apellidoCtrl.text,
              birthDate: _selectedBirthDate!,
              sexo: _selectedGender,
              avatar: _selectedAvatar,
            );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Perfil de ${saved.nombre} actualizado.'
                : 'Perfil de ${saved.nombre} creado correctamente.',
          ),
        ),
      );
      Navigator.pop(context, saved);
    } on ChildProfileException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar el perfil infantil: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAgeValid =
        _calculatedAge != null && ChildProfileModel.isValidAge(_calculatedAge!);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Editar perfil infantil' : 'Nuevo perfil infantil',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Elige un avatar',
                style: TextStyle(
                  fontFamily: HappyBeeTypography.titleFont,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: ChildAvatarCatalog.options.map((option) {
                  final selected = option.id == _selectedAvatar;
                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => setState(() => _selectedAvatar = option.id),
                    child: Container(
                      width: 96,
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 6,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? HappyBeeColors.warmHoneyCream
                            : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selected
                              ? HappyBeeColors.happyBlue
                              : HappyBeeColors.pastelBlue,
                          width: selected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ChildAvatarWidget(
                            avatarId: option.id,
                            radius: 24,
                            isSelected: selected,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            option.label,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nombreCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Nombre del niño/a'),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Este campo es obligatorio.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _apellidoCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Apellido'),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Este campo es obligatorio.'
                    : null,
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.cake_outlined,
                    color: HappyBeeColors.happyBlue,
                  ),
                  title: Text(
                    _selectedBirthDate == null
                        ? 'Seleccionar fecha de nacimiento'
                        : 'Nacimiento: ${_selectedBirthDate!.toIso8601String().split('T').first}',
                  ),
                  subtitle: _calculatedAge == null
                      ? const Text('Edad permitida: 7 a 12 años')
                      : Text(
                          isAgeValid
                              ? 'Edad calculada: $_calculatedAge años (válida)'
                              : 'Edad calculada: $_calculatedAge años — debe ser entre 7 y 12 años',
                          style: TextStyle(
                            color: isAgeValid
                                ? Colors.green.shade700
                                : Colors.red.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: _pickBirthDate,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedGender,
                decoration: const InputDecoration(labelText: 'Sexo'),
                items: ChildProfileModel.allowedGenders
                    .map(
                      (gender) => DropdownMenuItem(
                        value: gender,
                        child: Text(gender),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedGender = val);
                },
              ),
              const SizedBox(height: 24),
              _isSaving
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.save_outlined),
                      label: Text(
                        _isEditing
                            ? 'Guardar cambios'
                            : 'Crear perfil infantil',
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
