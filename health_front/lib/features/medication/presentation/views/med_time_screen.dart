import 'package:SurgeryPrepa/features/medication/models/medication_model.dart';
import 'package:SurgeryPrepa/features/medication/presentation/providers/medication_provider.dart';
import 'package:SurgeryPrepa/core/utils/input_validator.dart';
import 'package:SurgeryPrepa/core/providers/error_handler_provider.dart';
import 'package:SurgeryPrepa/services/medication_notification_helper.dart';
import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';


class MedicationTimeScreen extends StatefulWidget {
  final String medName;
  final String medType;
  final String frequency;

  const MedicationTimeScreen({super.key, required this.medName, this.medType = 'pill', required this.frequency});

  @override
  State<MedicationTimeScreen> createState() => _MedicationTimeScreenState();
}

class _MedicationTimeScreenState extends State<MedicationTimeScreen>
    with SingleTickerProviderStateMixin {
  int hour = 8;
  int minute = 0;
  late FixedExtentScrollController _hourController;
  late FixedExtentScrollController _minuteController;
  final TextEditingController _dosageCtrl = TextEditingController();
  final TextEditingController _instructionsCtrl = TextEditingController();
  final TextEditingController _notesCtrl = TextEditingController();
  DateTime? _startDate;
  DateTime? _endDate;
  bool _reminders = true;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _hourController = FixedExtentScrollController(initialItem: hour);
    _minuteController = FixedExtentScrollController(initialItem: minute);
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    _dosageCtrl.dispose();
    _instructionsCtrl.dispose();
    _notesCtrl.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  /// Show error dialog with title and message
  void _showErrorDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(title, style: const TextStyle(color: Colors.red, fontSize: 18)),
            ),
          ],
        ),
        content: Text(
          message,
          style: const TextStyle(fontSize: 14, height: 1.5),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK', style: TextStyle(color: AppColors.primaryMedium)),
          ),
        ],
      ),
    );
  }

  /// Parse backend error messages and return user-friendly text
  String _parseErrorMessage(String error) {
    // Check for common error patterns
    if (error.contains('Internal Server Error') || error.contains('500')) {
      return 'Une erreur serveur est survenue. Veuillez réessayer plus tard ou contacter l\'assistance.';
    }
    if (error.contains('Unauthorized') || error.contains('401')) {
      return 'Votre session a expiré. Veuillez vous reconnecter.';
    }
    if (error.contains('Forbidden') || error.contains('403')) {
      return 'Vous n\'avez pas l\'autorisation d\'ajouter des médicaments.';
    }
    if (error.contains('Bad Request') || error.contains('400')) {
      return 'Informations sur le médicament invalides. Veuillez vérifier tous les champs et réessayer.';
    }
    if (error.contains('Conflict') || error.contains('409')) {
      return 'Un médicament portant ce nom existe déjà pour cette période.';
    }
    if (error.contains('Network') || error.contains('Connection')) {
      return 'Erreur réseau. Veuillez vérifier votre connexion Internet.';
    }
    if (error.contains('Timeout')) {
      return 'Délai de demande dépassé. Le serveur a mis trop de temps à répondre. Veuillez réessayer.';
    }
    
    // Default fallback - try to extract a cleaner message
    if (error.contains('Error occurred: ')) {
      return error.split('Error occurred: ').last.replaceAll(RegExp(r'[^\w\s]'), '');
    }
    
    return 'Une erreur inattendue est survenue. Veuillez réessayer ou contacter l\'assistance.';
  }

  InputDecoration _enhancedInputDecoration({
    required String hintText,
    required IconData icon,
    bool alignTop = false,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: AppTextStyles.bodySmall.copyWith(color: AppColors.textHint),
      prefixIcon: alignTop
          ? Padding(
              padding: const EdgeInsets.only(top: 12),
              child: TintedIcon(icon: icon, color: AppColors.primaryMedium, size: 36, iconSize: 18),
            )
          : Padding(
              padding: const EdgeInsets.all(8),
              child: TintedIcon(icon: icon, color: AppColors.primaryMedium, size: 36, iconSize: 18),
            ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: BorderSide(color: AppColors.primaryMedium, width: 1.5),
      ),
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Bottom inset for keyboard-aware scrolling
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          /// Enhanced Header
          EnhancedHeader(
            title: 'Horaire de prise',
            trailingIcon: Icons.access_time_rounded,
            currentStep: 3,
            totalSteps: 4,
            onBack: () => Navigator.pop(context),
          ),

          /// Body content with fade animation
          Expanded(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.only(
                  left: AppSpacing.xl,
                  right: AppSpacing.xl,
                  top: AppSpacing.lg,
                  bottom: AppSpacing.lg + bottomInset,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Time Picker Section
                    GlassContainer(
                      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                      child: Column(
                        children: [
                          Text(
                            "Sélectionner l'heure",
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.textTertiary,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              /// HOUR PICKER
                              SizedBox(
                                height: 160,
                                width: 80,
                                child: CupertinoPicker.builder(
                                  scrollController: _hourController,
                                  itemExtent: 44,
                                  backgroundColor: Colors.transparent,
                                  magnification: 1.15,
                                  useMagnifier: true,
                                  onSelectedItemChanged: (i) => setState(() => hour = i),
                                  childCount: 24,
                                  itemBuilder: (context, i) => Center(
                                    child: Text(
                                      i.toString().padLeft(2, '0'),
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Text(
                                  ":",
                                  style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryMedium,
                                  ),
                                ),
                              ),

                              /// MINUTE PICKER
                              SizedBox(
                                height: 160,
                                width: 80,
                                child: CupertinoPicker.builder(
                                  scrollController: _minuteController,
                                  itemExtent: 44,
                                  backgroundColor: Colors.transparent,
                                  magnification: 1.15,
                                  useMagnifier: true,
                                  onSelectedItemChanged: (i) => setState(() => minute = i),
                                  childCount: 12,
                                  itemBuilder: (context, i) => Center(
                                    child: Text(
                                      (i * 5).toString().padLeft(2, '0'),
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SectionDivider(),

                    /// Dosage and Instructions Section
                    Text("Informations sur le dosage", style: AppTextStyles.sectionHeader),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _dosageCtrl,
                      style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
                      decoration: _enhancedInputDecoration(
                        hintText: 'ex. 500mg',
                        icon: Icons.local_pharmacy_outlined,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _instructionsCtrl,
                      style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
                      decoration: _enhancedInputDecoration(
                        hintText: 'ex. Prendre avec de la nourriture',
                        icon: Icons.info_outline,
                      ),
                    ),

                    const SectionDivider(),

                    /// Dates and Options Section
                    Text("Durée et paramètres", style: AppTextStyles.sectionHeader),
                    const SizedBox(height: 12),

                    /// START DATE
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        color: AppColors.surface,
                        boxShadow: AppShadows.card,
                      ),
                      child: Row(
                        children: [
                          TintedIcon(
                            icon: Icons.calendar_today_outlined,
                            color: AppColors.primaryMedium,
                            size: 36,
                            iconSize: 18,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Date de début',
                                  style: AppTextStyles.labelSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _startDate == null ? 'Sélectionner la date' : DateFormat('MMM dd, yyyy').format(_startDate!),
                                  style: AppTextStyles.body.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: _startDate == null ? AppColors.textHint : AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              final now = DateTime.now();
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: _startDate ?? now,
                                firstDate: DateTime(now.year - 2),
                                lastDate: DateTime(now.year + 5),
                              );

                              if (picked != null) {
                                setState(() {
                                  _startDate = picked;
                                  if (_endDate != null && _endDate!.isBefore(picked)) {
                                    _endDate = null;
                                  }
                                });
                              }
                            },
                            child: Text('Modifier', style: TextStyle(color: AppColors.primaryMedium, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    /// END DATE
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        color: AppColors.surface,
                        boxShadow: AppShadows.card,
                      ),
                      child: Row(
                        children: [
                          TintedIcon(
                            icon: Icons.calendar_today_outlined,
                            color: AppColors.primaryMedium,
                            size: 36,
                            iconSize: 18,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Date de fin (Optionnel)',
                                  style: AppTextStyles.labelSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _endDate == null ? 'Pas de date de fin' : DateFormat('MMM dd, yyyy').format(_endDate!),
                                  style: AppTextStyles.body.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: _endDate == null ? AppColors.textHint : AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: _startDate == null
                                ? null
                                : () async {
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate: _endDate ?? _startDate!,
                                      firstDate: _startDate!,
                                      lastDate: DateTime(_startDate!.year + 5),
                                    );

                                    if (picked != null) {
                                      setState(() => _endDate = picked);
                                    }
                                  },
                            child: Text('Modifier', style: TextStyle(color: AppColors.primaryMedium, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    /// REMINDERS TOGGLE
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        color: AppColors.surface,
                        boxShadow: AppShadows.card,
                      ),
                      child: Row(
                        children: [
                          TintedIcon(
                            icon: Icons.notifications_active_outlined,
                            color: AppColors.primaryMedium,
                            size: 36,
                            iconSize: 18,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Définir des rappels',
                              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          Switch(
                            value: _reminders,
                            activeColor: AppColors.primaryMedium,
                            onChanged: (v) => setState(() => _reminders = v),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    /// NOTES
                    TextField(
                      controller: _notesCtrl,
                      maxLines: 3,
                      style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
                      decoration: _enhancedInputDecoration(
                        hintText: 'Ajouter des notes...',
                        icon: Icons.note_outlined,
                        alignTop: true,
                      ),
                    ),

                    const SizedBox(height: 28),

                    /// ADD BUTTON
                    Consumer<MedicationProvider>(
                      builder: (context, provider, _) {
                        return EnhancedButton(
                          label: 'Ajouter le médicament',
                          icon: Icons.check_rounded,
                          isLoading: provider.loading,
                          onTap: provider.loading
                              ? null
                              : () async {
                                  final hh = hour.toString().padLeft(2, '0');
                                  final mm = (minute * 5).toString().padLeft(2, '0');
                                  final times = ["$hh:$mm"];

                                  final med = MedicationModel(
                                    name: widget.medName,
                                    type: widget.medType,
                                    dosage: _dosageCtrl.text.isEmpty ? null : _dosageCtrl.text,
                                    frequency: widget.frequency,
                                    times: times,
                                    instructions: _instructionsCtrl.text.isEmpty ? null : _instructionsCtrl.text,
                                    startDate: _startDate == null ? null : DateFormat('yyyy-MM-dd').format(_startDate!),
                                    endDate: _endDate == null ? null : DateFormat('yyyy-MM-dd').format(_endDate!),
                                    reminders: _reminders,
                                    notes: _notesCtrl.text.isEmpty ? null : _notesCtrl.text,
                                  );

                                  debugPrint('[MedicationTimeScreen] payload: ${med.toJson()}');

                                  // Validate form before submission using InputValidator
                                  if (!InputValidator.isNotEmpty(_dosageCtrl.text.trim())) {
                                    _showErrorDialog(context, 'Dosage manquant', InputValidator.getErrorMessage('dosage', null));
                                    return;
                                  }

                                  if (!InputValidator.isValidDosage(_dosageCtrl.text.trim())) {
                                    _showErrorDialog(context, 'Format de dosage invalide', 'Le dosage doit être au format: nombre + unité (ex. 500mg, 5ml)');
                                    return;
                                  }

                                  if (_startDate == null) {
                                    _showErrorDialog(context, 'Date de début manquante', 'Veuillez sélectionner une date de début pour le médicament.');
                                    return;
                                  }

                                  if (_endDate != null && _endDate!.isBefore(_startDate!)) {
                                    _showErrorDialog(context, 'Plage de dates non valide', 'La date de fin ne peut pas être antérieure à la date de début.');
                                    return;
                                  }

                                  if (!InputValidator.isNotEmpty(widget.medName.trim())) {
                                    _showErrorDialog(context, 'Nom du médicament invalide', InputValidator.getErrorMessage('medication', null));
                                    return;
                                  }

                                  try {
                                    await provider.addMedication(med);
                                    if (mounted) {
                                      // Schedule notification if reminders are enabled
                                      if (_reminders) {
                                        try {
                                          final notifHelper = MedicationNotificationHelper();
                                          // Generate a unique notification ID from the medication name hash
                                          final notifId = widget.medName.hashCode.abs() % 50000;
                                          final medTime = TimeOfDay(hour: hour, minute: minute * 5);
                                          bool scheduled = false;

                                          if (widget.frequency == 'daily' || widget.frequency == 'Tous les jours') {
                                            // Schedule daily recurring notification
                                            scheduled = await notifHelper.scheduleMedicationReminder(
                                              medicationId: notifId,
                                              medicationName: widget.medName,
                                              dosage: _dosageCtrl.text.isNotEmpty ? _dosageCtrl.text : 'Dose prescrite',
                                              time: medTime,
                                            );
                                          } else if (widget.frequency == 'weekly' || widget.frequency == 'Hebdomadaire') {
                                            // Schedule weekly notification (all 7 days by default, customize as needed)
                                            scheduled = await notifHelper.scheduleWeeklyMedicationReminder(
                                              medicationId: notifId,
                                              medicationName: widget.medName,
                                              dosage: _dosageCtrl.text.isNotEmpty ? _dosageCtrl.text : 'Dose prescrite',
                                              time: medTime,
                                              daysOfWeek: [1, 2, 3, 4, 5, 6, 7],
                                            );
                                          } else {
                                            // For any other frequency, default to daily
                                            scheduled = await notifHelper.scheduleMedicationReminder(
                                              medicationId: notifId,
                                              medicationName: widget.medName,
                                              dosage: _dosageCtrl.text.isNotEmpty ? _dosageCtrl.text : 'Dose prescrite',
                                              time: medTime,
                                            );
                                          }

                                          // Log active reminder count for diagnostics
                                          final activeCount = await notifHelper.getActiveMedicationReminders();
                                          debugPrint('📋 Active medication reminders after scheduling: $activeCount');

                                          if (!scheduled && mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(
                                                content: Text('⚠️ Le rappel n\'a pas pu être programmé. Vérifiez les autorisations de notification.'),
                                                backgroundColor: Colors.orange,
                                                duration: Duration(seconds: 4),
                                              ),
                                            );
                                          } else {
                                            debugPrint('✅ Medication notification scheduled for ${medTime.hour}:${medTime.minute}');
                                          }
                                        } catch (notifError) {
                                          debugPrint('⚠️ Failed to schedule notification: $notifError');
                                          // Don't block the user - medication was saved successfully
                                          if (mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(
                                                content: Text('⚠️ Erreur lors de la programmation du rappel.'),
                                                backgroundColor: Colors.orange,
                                                duration: Duration(seconds: 3),
                                              ),
                                            );
                                          }
                                        }
                                      }

                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('✅ Médicament ajouté avec succès'),
                                          backgroundColor: Colors.green,
                                          duration: Duration(seconds: 2),
                                        ),
                                      );
                                      Navigator.popUntil(context, (route) => route.isFirst);
                                    }
                                  } catch (e) {
                                    if (mounted) {
                                      final errorHandler = context.read<ErrorHandlerProvider>();
                                      String errorTitle = 'Erreur lors de l\'ajout du médicament';
                                      String errorMessage = _parseErrorMessage(e.toString());
                                      
                                      errorHandler.showError(
                                        title: errorTitle,
                                        message: errorMessage,
                                        code: 'MEDICATION_ADD_ERROR',
                                      );
                                      
                                      // Also show fallback dialog
                                      _showErrorDialog(context, errorTitle, errorMessage);
                                    }
                                  }
                                },
                        );
                      },
                    ),

                    const SizedBox(height: AppSpacing.xxl),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
