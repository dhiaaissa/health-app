import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';
import 'package:SurgeryPrepa/features/auth/presentation/providers/auth_provider.dart';
import 'package:SurgeryPrepa/features/fasting/data/models/fasting_instruction.dart';
import 'package:SurgeryPrepa/features/fasting/presentation/providers/fasting_provider.dart';
import 'package:SurgeryPrepa/services/fasting_notification_helper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FastingResultScreen extends StatefulWidget {
  const FastingResultScreen({super.key});

  @override
  State<FastingResultScreen> createState() => _FastingResultScreenState();
}

class _FastingResultScreenState extends State<FastingResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fastingProv = context.watch<FastingProvider>();
    final fastingStart = fastingProv.fastingStartDateTime;
    final fastingHours = fastingProv.fastingHours;

    if (fastingStart == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Text(
            "Données manquantes",
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // ══════ Enhanced Header ══════
          EnhancedHeader(
            title: "Heure de début du jeûne",
            trailingIcon: Icons.check_circle_rounded,
            currentStep: 2,
            totalSteps: 3,
            onBack: () => Navigator.pop(context),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 36),

                  // ══════ Pulsing Success Icon in GlassContainer ══════
                  GlassContainer(
                    padding: const EdgeInsets.all(24),
                    borderRadius: AppRadius.xl,
                    child: ScaleTransition(
                      scale: _pulseAnim,
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppGradients.accentSurface(AppColors.primary),
                          boxShadow: AppShadows.soft(AppColors.primary),
                        ),
                        child: const Icon(
                          Icons.check_circle_rounded,
                          size: 50,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  Text(
                    "Votre jeûne doit commencer à :",
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.textTertiary,
                      letterSpacing: 0.3,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ══════ Time Display ══════
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 20),
                    decoration: BoxDecoration(
                      gradient: AppGradients.primaryButton,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      boxShadow: AppShadows.button,
                    ),
                    child: Text(
                      "${fastingStart.hour.toString().padLeft(2, '0')}:${fastingStart.minute.toString().padLeft(2, '0')}",
                      style: const TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 4,
                        height: 1.0,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ══════ Date Badge ══════
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      border: Border.all(color: AppColors.border, width: 1.5),
                      boxShadow: AppShadows.card,
                    ),
                    child: Column(
                      children: [
                        Text(
                          "${fastingStart.day.toString().padLeft(2, '0')}/${fastingStart.month.toString().padLeft(2, '0')}/${fastingStart.year}",
                          style: AppTextStyles.cardTitle.copyWith(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getFormattedDay(fastingStart),
                          style: AppTextStyles.cardSubtitle,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ══════ Info Card ══════
                  AccentInfoCard(
                    accentColor: AppColors.amber,
                    icon: Icons.info_rounded,
                    title: "Durée du jeûne : $fastingHours heures",
                    subtitle:
                        "Pas de nourriture, d'eau ou de médicaments $fastingHours heures avant",
                  ),

                  // ══════ Notification info ══════
                  const SizedBox(height: 12),
                  AccentInfoCard(
                    accentColor: AppColors.teal,
                    icon: Icons.notifications_active_rounded,
                    title: "Rappels programmés",
                    subtitle:
                        "Vous recevrez des rappels avant et pendant votre période de jeûne.",
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          // ══════ Bottom Button ══════
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Consumer<FastingProvider>(
              builder: (context, provider, child) {
                return EnhancedButton(
                  label: "Terminé",
                  icon: Icons.check_rounded,
                  isLoading: provider.isLoading,
                  onTap: provider.isLoading
                      ? null
                      : () => _onConfirm(context, provider),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onConfirm(BuildContext context, FastingProvider provider) async {
    final authProv = context.read<AuthProvider>();
    final patientId = authProv.user is Map ? authProv.user['_id'] : '';

    final opDate = DateTime(
      provider.selectedDate!.year,
      provider.selectedDate!.month,
      provider.selectedDate!.day,
      provider.selectedTime?.hour ?? 0,
      provider.selectedTime?.minute ?? 0,
    );
    debugPrint('FastingResultScreen: Creating instruction with operationDate: $opDate');

    final instruction = FastingInstruction(
      id: '',
      patientId: patientId,
      doctorId: '',
      operationDate: opDate,
      operationType: provider.operationType ?? 'Intervention prévue',
      extraFastingRules: [
        'Jeûne complet ${provider.fastingHours}h avant l\'intervention'
      ],
      hygieneInstructions: [],
      administrativeInstructions: [],
      medicalExceptions: [],
      personalNotes: provider.tempPersonalNotes,
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final success = await provider.createFastingInstruction(instruction);
    if (success) {
      try {
        final fastingNotifHelper = FastingNotificationHelper();
        final fastingNotifId = opDate.millisecondsSinceEpoch.abs() % 10000;

        await fastingNotifHelper.scheduleFastingStartReminder(
          fastingId: fastingNotifId,
          surgeryDateTime: opDate,
          surgeryType: provider.operationType ?? 'Intervention prévue',
          fastingDuration: Duration(hours: provider.fastingHours),
        );

        await fastingNotifHelper.schedulePreSurgeryReminders(
          fastingId: fastingNotifId,
          surgeryDateTime: opDate,
          surgeryType: provider.operationType ?? 'Intervention prévue',
        );

        await fastingNotifHelper.scheduleFastingEndReminder(
          fastingId: fastingNotifId,
          surgeryDateTime: opDate,
          surgeryType: provider.operationType ?? 'Intervention prévue',
          recoveryDuration: const Duration(hours: 2),
        );

        debugPrint('✅ Fasting notifications scheduled for surgery at $opDate');
      } catch (notifError) {
        debugPrint('⚠️ Failed to schedule fasting notifications: $notifError');
      }

      provider.clearTempOnboardingData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Plan de jeûne enregistré !'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${provider.error}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _getFormattedDay(DateTime date) {
    final days = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];
    return days[date.weekday - 1];
  }
}
