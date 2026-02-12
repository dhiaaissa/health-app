import 'package:SurgeryPrepa/features/fasting/presentation/providers/fasting_provider.dart';
import 'package:SurgeryPrepa/core/utils/input_validator.dart';
import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'fasting_duration_screen.dart';

class SurgeryDateScreen extends StatefulWidget {
  const SurgeryDateScreen({super.key});

  @override
  State<SurgeryDateScreen> createState() => _SurgeryDateScreenState();
}

class _SurgeryDateScreenState extends State<SurgeryDateScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeIn;
  late Animation<Offset> _slideUp;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeIn = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideUp = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fastingProv = context.watch<FastingProvider>();
    final selectedDate = fastingProv.selectedDate;
    final selectedTime = fastingProv.selectedTime;
    final isReady = selectedDate != null &&
        selectedTime != null &&
        fastingProv.operationType != null &&
        fastingProv.operationType!.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          EnhancedHeader(
            title: "Détails de l'intervention",
            trailingIcon: Icons.calendar_today_rounded,
            currentStep: 0,
            totalSteps: 3,
            onBack: () => Navigator.pop(context),
          ),

          Expanded(
            child: FadeTransition(
              opacity: _fadeIn,
              child: SlideTransition(
                position: _slideUp,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ScreenTitleSection(
                        title: "Sélectionnez la date et\nl'heure de votre intervention",
                        subtitle: "Ces informations sont nécessaires pour calculer votre période de jeûne.",
                      ),
                      const SizedBox(height: 28),

                      EnhancedTile(
                        icon: Icons.medical_services_rounded,
                        iconColor: AppColors.accent,
                        label: "Type d'intervention",
                        value: fastingProv.operationType ?? "Saisissez le type",
                        isPlaceholder: fastingProv.operationType == null,
                        onTap: () async {
                          final type = await _showTextInputDialog(
                            context,
                            title: "Type d'intervention",
                            hint: "Ex: Chirurgie du genou",
                            initialValue: fastingProv.operationType,
                          );
                          if (type != null && type.isNotEmpty) {
                            if (InputValidator.isValidOperationType(type)) {
                              fastingProv.setOperationType(type);
                            } else {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                  content: Text(InputValidator.getErrorMessage('operation', null)),
                                  backgroundColor: AppColors.red,
                                ));
                              }
                            }
                          }
                        },
                      ),

                      EnhancedTile(
                        icon: Icons.calendar_month_rounded,
                        iconColor: AppColors.teal,
                        label: "Date",
                        value: selectedDate == null
                            ? "Sélectionner la date"
                            : "${selectedDate!.day.toString().padLeft(2, '0')}/${selectedDate!.month.toString().padLeft(2, '0')}/${selectedDate!.year}",
                        isPlaceholder: selectedDate == null,
                        onTap: () async {
                          final d = await showDatePicker(
                            context: context,
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2100),
                            initialDate: selectedDate ?? DateTime.now(),
                          );
                          if (d != null) fastingProv.setSelectedDate(d);
                        },
                      ),

                      EnhancedTile(
                        icon: Icons.access_time_filled_rounded,
                        iconColor: AppColors.orange,
                        label: "Heure",
                        value: selectedTime == null
                            ? "Sélectionner l'heure"
                            : selectedTime!.format(context),
                        isPlaceholder: selectedTime == null,
                        onTap: () async {
                          final t = await showTimePicker(
                            context: context,
                            initialTime: selectedTime ?? const TimeOfDay(hour: 8, minute: 0),
                          );
                          if (t != null) fastingProv.setSelectedTime(t);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ══════ Bottom Button ══════
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: EnhancedButton(
              label: "Suivant",
              icon: Icons.arrow_forward_rounded,
              onTap: isReady
                  ? () {
                      if (!InputValidator.isValidOperationType(fastingProv.operationType!)) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(InputValidator.getErrorMessage('operation', null)),
                          backgroundColor: AppColors.red,
                        ));
                        return;
                      }
                      Navigator.push(
                        context,
                        EnhancedPageRoute(child: const FastingDurationScreen()),
                      );
                    }
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Future<String?> _showTextInputDialog(
    BuildContext context, {
    required String title,
    required String hint,
    String? initialValue,
  }) async {
    final controller = TextEditingController(text: initialValue);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        title: Text(title, style: AppTextStyles.sectionHeader),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.textHint),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
            filled: true,
            fillColor: AppColors.surfaceVariant,
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Annuler", style: TextStyle(color: AppColors.textTertiary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text("Valider", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
