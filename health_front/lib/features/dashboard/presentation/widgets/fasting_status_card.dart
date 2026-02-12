import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';
import 'package:SurgeryPrepa/features/fasting/data/models/fasting_instruction.dart';
import 'package:SurgeryPrepa/features/fasting/presentation/views/fasting_instruction_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class FastingStatusCard extends StatelessWidget {
  final FastingInstruction instruction;

  const FastingStatusCard({super.key, required this.instruction});

  @override
  Widget build(BuildContext context) {
    final daysUntil = instruction.daysUntil;
    final statusColor = daysUntil <= 1 ? AppColors.orange : AppColors.primaryMedium;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FastingInstructionDetailScreen(instructionId: instruction.id),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border, width: 1),
          boxShadow: AppShadows.card,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  gradient: AppGradients.accentSurface(statusColor),
                ),
                child: Row(
                  children: [
                    TintedIcon(
                      icon: Icons.calendar_today,
                      color: statusColor,
                      size: 36,
                      iconSize: 18,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      daysUntil == 0
                          ? "Aujourd'hui"
                          : "Dans $daysUntil jour${daysUntil > 1 ? 's' : ''}",
                      style: AppTextStyles.cardTitle.copyWith(
                        color: statusColor,
                        fontSize: 14,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [statusColor, statusColor.withOpacity(0.75)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        boxShadow: AppShadows.soft(statusColor),
                      ),
                      child: Text(
                        "À venir",
                        style: AppTextStyles.labelSmall.copyWith(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            instruction.operationType ?? 'Opération prévue',
                            style: AppTextStyles.cardTitle.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat('EEEE d MMMM', 'fr_FR').format(instruction.operationDate),
                            style: AppTextStyles.cardSubtitle,
                          ),
                        ],
                      ),
                    ),
                    TintedIcon(
                      icon: Icons.medical_services_outlined,
                      color: AppColors.textTertiary,
                      size: 50,
                      iconSize: 26,
                    ),
                  ],
                ),
              ),
              if (instruction.extraFastingRules.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: AppGradients.accentSurface(AppColors.amber),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      border: Border.all(color: AppColors.amber.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const TintedIcon(
                          icon: Icons.warning_amber_rounded,
                          color: AppColors.orange,
                          size: 32,
                          iconSize: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            instruction.extraFastingRules.first,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
