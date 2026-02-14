import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';
import 'package:SurgeryPrepa/features/medication/presentation/views/med_frequency_screen.dart';
import 'package:flutter/material.dart';

String _mapFormToType(String display) {
  final key = display.toLowerCase();
  if (key.contains('pill')) return 'pill';
  if (key.contains('injection')) return 'injection';
  if (key.contains('liquid') || key.contains('solution')) return 'solution';
  if (key.contains('drop')) return 'drops';
  if (key.contains('inhaler')) return 'inhaler';
  if (key.contains('powder')) return 'powder';
  return 'other';
}

IconData _getFormIcon(String form) {
  switch (form) {
    case 'Pilule':
      return Icons.medication_rounded;
    case 'Injection':
      return Icons.vaccines_rounded;
    case 'Solution (liquide)':
      return Icons.water_drop_rounded;
    case 'Gouttes':
      return Icons.opacity_rounded;
    case 'Inhalateur':
      return Icons.air_rounded;
    case 'Poudre':
      return Icons.grain_rounded;
    default:
      return Icons.category_rounded;
  }
}

Color _getFormColor(String form) {
  switch (form) {
    case 'Pilule':
      return AppColors.primaryMedium;
    case 'Injection':
      return AppColors.red;
    case 'Solution (liquide)':
      return AppColors.teal;
    case 'Gouttes':
      return AppColors.accent;
    case 'Inhalateur':
      return AppColors.orange;
    case 'Poudre':
      return AppColors.amber;
    default:
      return AppColors.textTertiary;
  }
}

class MedicationFormScreen extends StatefulWidget {
  final String medName;
  const MedicationFormScreen({super.key, required this.medName});

  @override
  State<MedicationFormScreen> createState() => _MedicationFormScreenState();
}

class _MedicationFormScreenState extends State<MedicationFormScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  final _forms = const [
    "Pilule",
    "Injection",
    "Solution (liquide)",
    "Gouttes",
    "Inhalateur",
    "Poudre",
    "Autre",
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final truncatedName = widget.medName.length > 24
        ? '${widget.medName.substring(0, 24)}…'
        : widget.medName;

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          EnhancedHeader(
            title: truncatedName,
            trailingIcon: Icons.science_rounded,
            currentStep: 1,
            totalSteps: 4,
            onBack: () => Navigator.pop(context),
          ),
          Expanded(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ListView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                children: [
                  ScreenTitleSection(
                    title: 'Quelle est la forme du médicament ?',
                    subtitle:
                        'Sélectionnez la forme galénique de votre médicament.',
                  ),
                  const SizedBox(height: 24),
                  ..._forms.map((form) {
                    final icon = _getFormIcon(form);
                    final color = _getFormColor(form);
                    return EnhancedCard(
                      accentColor: color,
                      onTap: () {
                        final type = _mapFormToType(form);
                        Navigator.push(
                          context,
                          EnhancedPageRoute(
                            child: MedicationFrequencyScreen(
                              medName: widget.medName,
                              medType: type,
                            ),
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          TintedIcon(icon: icon, color: color),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              form,
                              style: AppTextStyles.cardTitle,
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: AppColors.textTertiary,
                            size: 18,
                          ),
                        ],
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
