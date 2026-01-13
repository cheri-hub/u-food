// lib/ui/screens/food_record_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../data/models/event.dart';
import '../../data/models/tag.dart';
import '../../providers/events_provider.dart';
import '../widgets/context_tag_selector.dart';
import '../widgets/sensory_scale.dart';

/// Tela de registro alimentar ("O Objeto")
class FoodRecordScreen extends StatefulWidget {
  final Event? eventToEdit;

  const FoodRecordScreen({super.key, this.eventToEdit});

  @override
  State<FoodRecordScreen> createState() => _FoodRecordScreenState();
}

class _FoodRecordScreenState extends State<FoodRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _imagePicker = ImagePicker();

  String? _imagePath;
  LocationTag? _selectedLocation;
  CompanyTag? _selectedCompany;
  TasteLevel? _selectedTaste;
  SatietyLevel? _selectedSatiety;
  bool _isSaving = false;

  bool get _isEditing => widget.eventToEdit != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _loadEventData();
    }
  }

  void _loadEventData() {
    final event = widget.eventToEdit!;
    _descriptionController.text = event.contentText ?? '';
    _imagePath = event.imagePath;
    _selectedTaste = event.taste;
    _selectedSatiety = event.satiety;
    // Tags serão carregadas separadamente se necessário
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() {
          _imagePath = image.path;
        });
        HapticFeedback.lightImpact();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao capturar imagem: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedTaste == null || _selectedSatiety == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, selecione sabor e saciedade'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      if (_isEditing) {
        // Atualizar evento existente
        final updatedEvent = widget.eventToEdit!.copyWith(
          contentText: _descriptionController.text.trim(),
          imagePath: _imagePath,
          satietyLevel: _selectedSatiety!.value,
          tasteLevel: _selectedTaste!.value,
        );

        final List<Tag> tags = [];
        if (_selectedLocation != null) {
          tags.add(Tag.location(
              eventId: updatedEvent.id, location: _selectedLocation!));
        }
        if (_selectedCompany != null) {
          tags.add(Tag.company(
              eventId: updatedEvent.id, company: _selectedCompany!));
        }

        await context
            .read<EventsProvider>()
            .updateEvent(updatedEvent, tags: tags);
      } else {
        // Criar novo evento
        await context.read<EventsProvider>().addFoodEvent(
              description: _descriptionController.text.trim(),
              imagePath: _imagePath,
              satietyLevel: _selectedSatiety!.value,
              tasteLevel: _selectedTaste!.value,
              location: _selectedLocation,
              company: _selectedCompany,
            );
      }

      HapticFeedback.mediumImpact();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing
                ? 'Registro atualizado!'
                : AppStrings.savedSuccessfully),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao salvar: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Registro' : AppStrings.foodRecord),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  )
                : const Text(AppStrings.save),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Emoji header
              const Center(child: Text('🍽️', style: TextStyle(fontSize: 48))),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'O que você comeu?',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 24),

              // Descrição
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  hintText: AppStrings.foodDescriptionHint,
                  prefixIcon: Icon(Icons.edit_note),
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Descreva o que você comeu';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Foto
              _buildImageSection(),
              const SizedBox(height: 32),

              // Contexto - Onde
              LocationTagSelector(
                selected: _selectedLocation,
                onSelected: (location) {
                  setState(() => _selectedLocation = location);
                  HapticFeedback.selectionClick();
                },
              ),
              const SizedBox(height: 24),

              // Contexto - Com quem
              CompanyTagSelector(
                selected: _selectedCompany,
                onSelected: (company) {
                  setState(() => _selectedCompany = company);
                  HapticFeedback.selectionClick();
                },
              ),
              const SizedBox(height: 32),

              // Divider
              const Divider(),
              const SizedBox(height: 16),

              Text(
                'Escala Sensorial (Pós-ato)',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 24),

              // Sabor
              TasteScaleSelector(
                selected: _selectedTaste,
                onSelected: (taste) {
                  setState(() => _selectedTaste = taste);
                  HapticFeedback.selectionClick();
                },
              ),
              const SizedBox(height: 24),

              // Saciedade
              SatietyScaleSelector(
                selected: _selectedSatiety,
                onSelected: (satiety) {
                  setState(() => _selectedSatiety = satiety);
                  HapticFeedback.selectionClick();
                },
              ),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    if (_imagePath != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                Image.file(
                  File(_imagePath!),
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton(
                    onPressed: () {
                      setState(() => _imagePath = null);
                      HapticFeedback.lightImpact();
                    },
                    icon: const Icon(Icons.close),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black54,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return OutlinedButton.icon(
      onPressed: _pickImage,
      icon: const Icon(Icons.camera_alt),
      label: const Text(AppStrings.addPhoto),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        side: BorderSide(color: AppColors.primary.withValues(alpha: 0.5)),
      ),
    );
  }
}
