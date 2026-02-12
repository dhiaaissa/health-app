import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';
import 'package:SurgeryPrepa/features/fasting/presentation/providers/fasting_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'surgery_date_screen.dart';

class UploadInstructionsScreen extends StatelessWidget {
  const UploadInstructionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EnhancedHeader(
              title: 'Instructions préopératoires',
              trailingIcon: Icons.description,
              onBack: () => Navigator.pop(context),
              currentStep: 0,
              totalSteps: 0,
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xxl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.sm),
                    const ScreenTitleSection(
                      title: 'Téléchargez vos instructions',
                      subtitle: 'Ajoutez vos documents préopératoires pour les consulter facilement.',
                    ),

                    const SizedBox(height: AppSpacing.xxl),

                    EnhancedCard(
                      onTap: () {},
                      accentColor: AppColors.red,
                      child: Row(
                        children: [
                          TintedIcon(
                            icon: Icons.picture_as_pdf,
                            color: AppColors.red,
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: Text(
                              'Télécharger PDF',
                              style: AppTextStyles.cardTitle,
                            ),
                          ),
                          Icon(Icons.arrow_forward_ios, color: AppColors.textHint, size: 18),
                        ],
                      ),
                    ),

                    EnhancedCard(
                      onTap: () {},
                      accentColor: AppColors.primaryMedium,
                      child: Row(
                        children: [
                          TintedIcon(
                            icon: Icons.image,
                            color: AppColors.primaryMedium,
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: Text(
                              'Télécharger Image',
                              style: AppTextStyles.cardTitle,
                            ),
                          ),
                          Icon(Icons.arrow_forward_ios, color: AppColors.textHint, size: 18),
                        ],
                      ),
                    ),

                    EnhancedCard(
                      onTap: () => _showNoteDialog(context),
                      accentColor: AppColors.green,
                      child: Row(
                        children: [
                          TintedIcon(
                            icon: Icons.note_add,
                            color: AppColors.green,
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: Text(
                              'Ajouter une note',
                              style: AppTextStyles.cardTitle,
                            ),
                          ),
                          Icon(Icons.arrow_forward_ios, color: AppColors.textHint, size: 18),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Display added notes
                    Consumer<FastingProvider>(
                      builder: (context, provider, child) {
                        if (provider.tempPersonalNotes.isEmpty) return const SizedBox.shrink();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Notes ajoutées :',
                              style: AppTextStyles.sectionHeader,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            ...provider.tempPersonalNotes.map((note) => EnhancedCard(
                              accentColor: AppColors.green,
                              child: Row(
                                children: [
                                  TintedIcon(
                                    icon: Icons.note,
                                    color: AppColors.green,
                                    size: 36,
                                    iconSize: 18,
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Text(note, style: AppTextStyles.body),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.delete, color: AppColors.red),
                                    onPressed: () {
                                      // Could add removal logic if needed
                                    },
                                  ),
                                ],
                              ),
                            )),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: EnhancedButton(
                label: 'Continuer',
                icon: Icons.arrow_forward,
                onTap: () {
                  Navigator.push(
                    context,
                    EnhancedPageRoute(child: const SurgeryDateScreen()),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showNoteDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        title: Text(
          'Ajouter une note',
          style: AppTextStyles.sectionHeader,
        ),
        content: TextField(
          controller: controller,
          style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Saisissez votre note ici...',
            hintStyle: AppTextStyles.bodySmall.copyWith(color: AppColors.textHint),
            filled: true,
            fillColor: AppColors.surfaceVariant,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              borderSide: const BorderSide(color: AppColors.primaryMedium, width: 2),
            ),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Annuler',
              style: AppTextStyles.body.copyWith(color: AppColors.textTertiary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                context.read<FastingProvider>().addTempPersonalNote(controller.text.trim());
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryMedium,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
            ),
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }
}
