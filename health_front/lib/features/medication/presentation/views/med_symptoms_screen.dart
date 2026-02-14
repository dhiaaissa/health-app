import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';
import 'package:SurgeryPrepa/features/medication/presentation/views/med_frequency_screen.dart';
import 'package:flutter/material.dart';

class MedicationSymptomsScreen extends StatelessWidget {
  final String medName;
  const MedicationSymptomsScreen({super.key, required this.medName});

  final List<String> symptoms = const [
    "Maux de tête",
    "Somnolence",
    "Douleur",
    "Fièvre",
    "Toux",
    "Problèmes d'estomac",
    "Autre"
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EnhancedHeader(
            title: medName,
            trailingIcon: Icons.medical_services,
            onBack: () => Navigator.pop(context),
            currentStep: 3,
            totalSteps: 4,
          ),

          /// LIST OF SYMPTOMS (everything scrollable)
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              children: [
                const SizedBox(height: AppSpacing.xxl),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                  child: const ScreenTitleSection(
                    title: 'Quels symptômes traite-t-il ?',
                    subtitle: 'Sélectionnez le symptôme principal traité par ce médicament.',
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                /// Skip button
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        EnhancedPageRoute(
                          child: MedicationFrequencyScreen(
                            medName: medName,
                            medType: 'pill',
                          ),
                        ),
                      );
                    },
                    child: Text(
                      'Passer',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: AppSpacing.sm),

                ...List.generate(symptoms.length, (i) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: i < symptoms.length - 1 ? AppSpacing.sm : 0),
                    child: EnhancedCard(
                      onTap: () {
                        Navigator.push(
                          context,
                          EnhancedPageRoute(
                            child: MedicationFrequencyScreen(
                              medName: medName,
                              medType: 'pill',
                            ),
                          ),
                        );
                      },
                      accentColor: AppColors.primaryMedium,
                      margin: EdgeInsets.zero,
                      child: Row(
                        children: [
                          TintedIcon(
                            icon: Icons.healing,
                            color: AppColors.primaryMedium,
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: Text(
                              symptoms[i],
                              style: AppTextStyles.cardTitle,
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios,
                            color: AppColors.textHint,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
