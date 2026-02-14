import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';
import 'package:SurgeryPrepa/features/medication/presentation/views/med_time_screen.dart';
import 'package:flutter/material.dart';

class MedicationFrequencyScreen extends StatefulWidget {
  final String medName;
  final String medType;

  const MedicationFrequencyScreen({super.key, required this.medName, this.medType = 'pill'});

  @override
  State<MedicationFrequencyScreen> createState() => _MedicationFrequencyScreenState();
}

class _MedicationFrequencyScreenState extends State<MedicationFrequencyScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;

  // Use labels that directly map to backend enum values. Labels are user-friendly,
  // values are the exact enum strings expected by the server.
  final List<Map<String, String>> frequencies = const [
    {'label': 'Une fois par jour', 'value': 'once_daily'},
    {'label': 'Deux fois par jour', 'value': 'twice_daily'},
    {'label': 'Trois fois par jour', 'value': 'three_times_daily'},
    {'label': 'Quatre fois par jour', 'value': 'four_times_daily'},
    {'label': 'Au besoin', 'value': 'as_needed'},
    {'label': 'Calendrier personnalisé', 'value': 'custom'},
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EnhancedHeader(
            title: 'Fréquence',
            trailingIcon: Icons.calendar_month_rounded,
            currentStep: 2,
            totalSteps: 4,
            onBack: () => Navigator.pop(context),
          ),
          Expanded(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                children: [
                  const ScreenTitleSection(
                    title: 'À quelle fréquence le prenez-vous ?',
                    subtitle: 'Sélectionnez la fréquence de prise recommandée.',
                  ),
                  const SizedBox(height: 24),
                  ...List.generate(frequencies.length, (i) {
                    final entry = frequencies[i];
                    final label = entry['label']!;
                    final value = entry['value']!;
                    final isCustom = value == 'custom';

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: EnhancedCard(
                        onTap: () {
                          Navigator.push(
                            context,
                            EnhancedPageRoute(
                              child: MedicationTimeScreen(
                                medName: widget.medName,
                                medType: widget.medType,
                                frequency: value,
                              ),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            TintedIcon(
                              icon: isCustom
                                  ? Icons.tune_rounded
                                  : Icons.schedule,
                              color: isCustom
                                  ? AppColors.accent
                                  : AppColors.primaryMedium,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                label,
                                style: AppTextStyles.cardTitle,
                              ),
                            ),
                            Icon(
                              isCustom
                                  ? Icons.tune_rounded
                                  : Icons.chevron_right_rounded,
                              color: AppColors.textTertiary,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
