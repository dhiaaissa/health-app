import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';
import 'package:SurgeryPrepa/features/fasting/presentation/providers/fasting_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class FastingInstructionDetailScreen extends StatefulWidget {
  final String instructionId;
  const FastingInstructionDetailScreen({
    Key? key,
    required this.instructionId,
  }) : super(key: key);

  @override
  State<FastingInstructionDetailScreen> createState() => _FastingInstructionDetailScreenState();
}

class _FastingInstructionDetailScreenState extends State<FastingInstructionDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FastingProvider>().fetchFastingInstruction(widget.instructionId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<FastingProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return Column(
              children: [
                EnhancedHeader(
                  title: 'Détails de l\'instruction',
                  trailingIcon: Icons.description,
                  onBack: () => Navigator.pop(context),
                  currentStep: 0,
                  totalSteps: 0,
                ),
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primaryMedium),
                  ),
                ),
              ],
            );
          }

          if (provider.error != null) {
            return Column(
              children: [
                EnhancedHeader(
                  title: 'Détails de l\'instruction',
                  trailingIcon: Icons.description,
                  onBack: () => Navigator.pop(context),
                  currentStep: 0,
                  totalSteps: 0,
                ),
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xxl),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TintedIcon(
                            icon: Icons.error_outline,
                            color: AppColors.red,
                            size: 72,
                            iconSize: 36,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'Erreur: ${provider.error}',
                            style: AppTextStyles.body.copyWith(color: AppColors.red),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.xxl),
                          EnhancedButton(
                            label: 'Réessayer',
                            icon: Icons.refresh,
                            onTap: () {
                              provider.clearError();
                              provider.fetchFastingInstruction(widget.instructionId);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          final instruction = provider.currentInstruction;
          if (instruction == null) {
            return Column(
              children: [
                EnhancedHeader(
                  title: 'Détails de l\'instruction',
                  trailingIcon: Icons.description,
                  onBack: () => Navigator.pop(context),
                  currentStep: 0,
                  totalSteps: 0,
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      'Instruction non trouvée',
                      style: AppTextStyles.body,
                    ),
                  ),
                ),
              ],
            );
          }

          final dateStr = DateFormat('EEEE dd MMMM yyyy', 'fr_FR').format(instruction.operationDate);

          return Column(
            children: [
              EnhancedHeader(
                title: instruction.operationType ?? 'Détails de l\'instruction',
                trailingIcon: Icons.description,
                onBack: () => Navigator.pop(context),
                currentStep: 0,
                totalSteps: 0,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Summary info cards
                      AccentInfoCard(
                        accentColor: AppColors.primaryMedium,
                        icon: Icons.calendar_today,
                        title: 'Date d\'opération',
                        subtitle: dateStr,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AccentInfoCard(
                        accentColor: instruction.daysUntilOperation <= 3
                            ? AppColors.orange
                            : AppColors.teal,
                        icon: Icons.timer,
                        title: 'Compte à rebours',
                        subtitle: '${instruction.daysUntilOperation} jours restants',
                      ),
                      const SizedBox(height: AppSpacing.xxl),

                      // Fasting Rules
                      if (instruction.extraFastingRules.isNotEmpty) ...[
                        _buildSectionTitle('Règles de jeûne', Icons.rule),
                        _buildChecklistCard(instruction.extraFastingRules, AppColors.orange),
                        const SizedBox(height: AppSpacing.xl),
                      ],

                      // Hygiene
                      if (instruction.hygieneInstructions.isNotEmpty) ...[
                        _buildSectionTitle('Hygiène & Préparation', Icons.clean_hands),
                        _buildChecklistCard(instruction.hygieneInstructions, AppColors.teal),
                        const SizedBox(height: AppSpacing.xl),
                      ],

                      // Administrative
                      if (instruction.administrativeInstructions.isNotEmpty) ...[
                        _buildSectionTitle('Instructions administratives', Icons.assignment),
                        _buildChecklistCard(instruction.administrativeInstructions, AppColors.primaryMedium),
                        const SizedBox(height: AppSpacing.xl),
                      ],

                      // Medical Exceptions
                      if (instruction.medicalExceptions.isNotEmpty) ...[
                        _buildSectionTitle('Exceptions médicales', Icons.medical_services),
                        EnhancedCard(
                          accentColor: AppColors.green,
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Column(
                            children: instruction.medicalExceptions
                                .map((e) => Padding(
                                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Icon(Icons.check_circle, color: AppColors.green, size: 20),
                                          const SizedBox(width: AppSpacing.md),
                                          Expanded(
                                            child: Text(e, style: AppTextStyles.body),
                                          ),
                                        ],
                                      ),
                                    ))
                                .toList(),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                      ],

                      // Personal Notes
                      if (instruction.personalNotes.isNotEmpty) ...[
                        _buildSectionTitle('Notes personnelles', Icons.note),
                        _buildChecklistCard(instruction.personalNotes, AppColors.accent),
                        const SizedBox(height: AppSpacing.xl),
                      ],

                      // Doctor's Notes
                      if (instruction.doctorNotes != null && instruction.doctorNotes!.isNotEmpty) ...[
                        _buildSectionTitle('Notes du médecin', Icons.speaker_notes),
                        EnhancedCard(
                          accentColor: AppColors.primaryMedium,
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          child: Text(
                            instruction.doctorNotes!,
                            style: AppTextStyles.body.copyWith(
                              fontStyle: FontStyle.italic,
                              color: AppColors.primaryDeep,
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: AppSpacing.md),
      child: Row(
        children: [
          TintedIcon(
            icon: icon,
            color: AppColors.primaryDeep,
            size: 36,
            iconSize: 18,
          ),
          const SizedBox(width: AppSpacing.md),
          Text(title, style: AppTextStyles.sectionHeader),
        ],
      ),
    );
  }

  Widget _buildChecklistCard(List<String> items, Color accentColor) {
    return EnhancedCard(
      accentColor: accentColor,
      child: Column(
        children: items.asMap().entries.map((entry) {
          final isLast = entry.key == items.length - 1;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check_box_outline_blank, color: accentColor, size: 22),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Text(
                        entry.value,
                        style: AppTextStyles.body,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isLast)
                Divider(height: 1, indent: 38, color: AppColors.divider),
            ],
          );
        }).toList(),
      ),
    );
  }
}
