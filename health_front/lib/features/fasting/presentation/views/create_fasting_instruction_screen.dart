import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';
import 'package:SurgeryPrepa/features/fasting/data/models/fasting_instruction.dart';
import 'package:SurgeryPrepa/features/fasting/presentation/providers/fasting_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class CreateFastingInstructionScreen extends StatefulWidget {
  final String patientId;
  const CreateFastingInstructionScreen({
    Key? key,
    required this.patientId,
  }) : super(key: key);

  @override
  State<CreateFastingInstructionScreen> createState() =>
      _CreateFastingInstructionScreenState();
}

class _CreateFastingInstructionScreenState
    extends State<CreateFastingInstructionScreen> {
  final _formKey = GlobalKey<FormState>();
  
  DateTime? _operationDate;
  String _operationType = '';
  String _doctorNotes = '';
  
  final List<String> _extraFastingRules = [];
  final List<String> _hygieneInstructions = [];
  final List<String> _administrativeInstructions = [];
  final List<String> _medicalExceptions = [];
  final List<String> _personalNotes = [];

  final _fastingRuleController = TextEditingController();
  final _hygieneController = TextEditingController();
  final _adminController = TextEditingController();
  final _exceptionController = TextEditingController();
  final _noteController = TextEditingController();

  InputDecoration _enhancedInputDecoration({
    required String labelText,
    required IconData prefixIcon,
    String? hintText,
  }) {
    return InputDecoration(
      labelText: labelText.isNotEmpty ? labelText : null,
      hintText: hintText,
      labelStyle: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
      hintStyle: AppTextStyles.bodySmall.copyWith(color: AppColors.textHint),
      prefixIcon: Icon(prefixIcon, color: AppColors.primaryMedium, size: 22),
      filled: true,
      fillColor: AppColors.surface,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: const BorderSide(color: AppColors.border, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: const BorderSide(color: AppColors.primaryMedium, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: BorderSide(color: AppColors.red, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: BorderSide(color: AppColors.red, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.lg,
      ),
    );
  }

  @override
  void dispose() {
    _fastingRuleController.dispose();
    _hygieneController.dispose();
    _adminController.dispose();
    _exceptionController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _operationDate = picked;
      });
    }
  }

  void _addItem(List<String> list, TextEditingController controller) {
    if (controller.text.trim().isNotEmpty) {
      setState(() {
        list.add(controller.text.trim());
        controller.clear();
      });
    }
  }

  void _removeItem(List<String> list, int index) {
    setState(() {
      list.removeAt(index);
    });
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_operationDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Veuillez sélectionner une date d\'opération'),
          backgroundColor: AppColors.orange,
        ),
      );
      return;
    }
    _formKey.currentState!.save();

    final instruction = FastingInstruction(
      id: '', // Set by backend
      patientId: widget.patientId,
      doctorId: '', // Set by backend from auth token
      operationDate: _operationDate!,
      operationType: _operationType,
      extraFastingRules: _extraFastingRules,
      hygieneInstructions: _hygieneInstructions,
      administrativeInstructions: _administrativeInstructions,
      medicalExceptions: _medicalExceptions,
      personalNotes: _personalNotes,
      isActive: true,
      doctorNotes: _doctorNotes.isEmpty ? null : _doctorNotes,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final provider = context.read<FastingProvider>();
    final success = await provider.createFastingInstruction(instruction);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Instruction créée avec succès'),
          backgroundColor: AppColors.green,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: ${provider.error}'),
          backgroundColor: AppColors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          EnhancedHeader(
            title: 'Créer une instruction',
            trailingIcon: Icons.note_add,
            onBack: () => Navigator.pop(context),
            currentStep: 0,
            totalSteps: 0,
          ),
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  const SizedBox(height: AppSpacing.sm),

                  // Operation Type
                  TextFormField(
                    decoration: _enhancedInputDecoration(
                      labelText: 'Type d\'opération',
                      prefixIcon: Icons.medical_services,
                    ),
                    style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez saisir le type d\'opération';
                      }
                      return null;
                    },
                    onSaved: (value) => _operationType = value!,
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Operation Date
                  InkWell(
                    onTap: _selectDate,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: InputDecorator(
                      decoration: _enhancedInputDecoration(
                        labelText: 'Date d\'opération',
                        prefixIcon: Icons.calendar_today,
                      ),
                      child: Text(
                        _operationDate == null
                            ? 'Sélectionner une date'
                            : DateFormat('dd/MM/yyyy').format(_operationDate!),
                        style: AppTextStyles.body.copyWith(
                          color: _operationDate == null
                              ? AppColors.textHint
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // List Sections
                  _buildListSection(
                    title: 'Règles de jeûne',
                    items: _extraFastingRules,
                    controller: _fastingRuleController,
                    icon: Icons.rule,
                    accentColor: AppColors.orange,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  _buildListSection(
                    title: 'Instructions d\'hygiène',
                    items: _hygieneInstructions,
                    controller: _hygieneController,
                    icon: Icons.clean_hands,
                    accentColor: AppColors.teal,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  _buildListSection(
                    title: 'Instructions administratives',
                    items: _administrativeInstructions,
                    controller: _adminController,
                    icon: Icons.assignment,
                    accentColor: AppColors.primaryMedium,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  _buildListSection(
                    title: 'Exceptions médicales',
                    items: _medicalExceptions,
                    controller: _exceptionController,
                    icon: Icons.health_and_safety,
                    accentColor: AppColors.green,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  _buildListSection(
                    title: 'Notes personnelles',
                    items: _personalNotes,
                    controller: _noteController,
                    icon: Icons.note,
                    accentColor: AppColors.accent,
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Doctor's Notes
                  TextFormField(
                    decoration: _enhancedInputDecoration(
                      labelText: 'Notes du docteur',
                      prefixIcon: Icons.notes,
                    ),
                    style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
                    maxLines: 4,
                    onSaved: (value) => _doctorNotes = value ?? '',
                  ),
                  const SizedBox(height: AppSpacing.xxxl),

                  // Submit Button
                  Consumer<FastingProvider>(
                    builder: (context, provider, child) {
                      return EnhancedButton(
                        label: 'Créer l\'instruction',
                        icon: Icons.check_circle,
                        isLoading: provider.isLoading,
                        onTap: provider.isLoading ? null : _submitForm,
                      );
                    },
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListSection({
    required String title,
    required List<String> items,
    required TextEditingController controller,
    required IconData icon,
    required Color accentColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            TintedIcon(icon: icon, color: accentColor, size: 32, iconSize: 16),
            const SizedBox(width: AppSpacing.sm),
            Text(title, style: AppTextStyles.sectionHeader),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
                decoration: _enhancedInputDecoration(
                  labelText: '',
                  prefixIcon: icon,
                  hintText: 'Ajouter...',
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                onTap: () => _addItem(items, controller),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    gradient: AppGradients.primaryButton,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    boxShadow: AppShadows.button,
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 24),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (items.isNotEmpty)
          ...items.asMap().entries.map((entry) {
            return EnhancedCard(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              accentColor: accentColor,
              child: Row(
                children: [
                  Icon(icon, size: 20, color: accentColor),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(entry.value, style: AppTextStyles.body),
                  ),
                  IconButton(
                    icon: Icon(Icons.remove_circle_outline, color: AppColors.red),
                    onPressed: () => _removeItem(items, entry.key),
                  ),
                ],
              ),
            );
          }).toList(),
      ],
    );
  }
}
