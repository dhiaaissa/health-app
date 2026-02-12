import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';
import 'package:SurgeryPrepa/features/fasting/data/models/fasting_instruction.dart';
import 'package:SurgeryPrepa/features/fasting/presentation/providers/fasting_provider.dart';
import 'package:SurgeryPrepa/features/fasting/presentation/views/fasting_instruction_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class FastingInstructionsScreen extends StatefulWidget {
  const FastingInstructionsScreen({Key? key}) : super(key: key);

  @override
  State<FastingInstructionsScreen> createState() => _FastingInstructionsScreenState();
}

class _FastingInstructionsScreenState extends State<FastingInstructionsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FastingProvider>().fetchFastingInstructions(
        active: true,
        upcoming: true,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          EnhancedHeader(
            title: 'Instructions de Jeûne',
            trailingIcon: Icons.assignment_outlined,
            onBack: () => Navigator.pop(context),
            currentStep: 0,
            totalSteps: 0,
          ),
          Expanded(
            child: Consumer<FastingProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryMedium,
                    ),
                  );
                }

                if (provider.error != null) {
                  return Center(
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
                              provider.fetchFastingInstructions(
                                active: true,
                                upcoming: true,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (provider.instructions.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TintedIcon(
                          icon: Icons.assignment_outlined,
                          color: AppColors.textTertiary,
                          size: 80,
                          iconSize: 40,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Pas d\'instructions de jeûne trouvées',
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  color: AppColors.primaryMedium,
                  onRefresh: () => provider.fetchFastingInstructions(
                    active: true,
                    upcoming: true,
                  ),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: provider.instructions.length,
                    itemBuilder: (context, index) {
                      final instruction = provider.instructions[index];
                      return _FastingInstructionCard(
                        instruction: instruction,
                        onTap: () {
                          Navigator.push(
                            context,
                            EnhancedPageRoute(
                              child: FastingInstructionDetailScreen(
                                instructionId: instruction.id,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FastingInstructionCard extends StatelessWidget {
  final FastingInstruction instruction;
  final VoidCallback onTap;

  const _FastingInstructionCard({
    Key? key,
    required this.instruction,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final daysUntil = instruction.daysUntilOperation;
    final isUrgent = daysUntil <= 3 && daysUntil >= 0;
    final dateStr = DateFormat('dd MMM yyyy').format(instruction.operationDate);

    return EnhancedCard(
      onTap: onTap,
      accentColor: instruction.isToday
          ? AppColors.red
          : (isUrgent ? AppColors.orange : AppColors.primaryMedium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TintedIcon(
                icon: instruction.isToday ? Icons.today : Icons.calendar_today,
                color: instruction.isToday
                    ? AppColors.red
                    : (isUrgent ? AppColors.orange : AppColors.primaryMedium),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      instruction.operationType ?? 'Opération prévue',
                      style: AppTextStyles.cardTitle,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      dateStr,
                      style: AppTextStyles.cardSubtitle,
                    ),
                  ],
                ),
              ),
              if (instruction.isToday)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE53935), Color(0xFFEF5350)],
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: Text(
                    'AUJOURD\'HUI',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: Colors.white,
                      fontSize: 10,
                    ),
                  ),
                ),
            ],
          ),
          const SectionDivider(),
          Row(
            children: [
              _InfoItem(
                icon: Icons.access_time_filled,
                label: daysUntil >= 0 ? '$daysUntil jours' : 'Terminé',
                color: daysUntil >= 0 ? AppColors.textSecondary : AppColors.red,
              ),
              const SizedBox(width: AppSpacing.lg),
              if (instruction.doctor != null)
                _InfoItem(
                  icon: Icons.person,
                  label: 'Dr. ${instruction.doctor!.name}',
                  color: AppColors.textSecondary,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (instruction.extraFastingRules.isNotEmpty)
                _Badge(label: '${instruction.extraFastingRules.length} Règles', color: AppColors.primaryMedium),
              if (instruction.hygieneInstructions.isNotEmpty)
                _Badge(label: '${instruction.hygieneInstructions.length} Hygiène', color: AppColors.teal),
              if (instruction.medicalExceptions.isNotEmpty)
                _Badge(label: '${instruction.medicalExceptions.length} Exceptions', color: AppColors.accent),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoItem({
    Key? key,
    required this.icon,
    required this.label,
    required this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color.withOpacity(0.7)),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({
    Key? key,
    required this.label,
    required this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        gradient: AppGradients.accentSurface(color),
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSmall.copyWith(
          color: color,
          fontSize: 12,
        ),
      ),
    );
  }
}
