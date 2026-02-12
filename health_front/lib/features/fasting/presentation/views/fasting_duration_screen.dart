import 'package:SurgeryPrepa/features/fasting/presentation/providers/fasting_provider.dart';
import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'fasting_result_screen.dart';

class FastingDurationScreen extends StatefulWidget {
  const FastingDurationScreen({super.key});

  @override
  State<FastingDurationScreen> createState() => _FastingDurationScreenState();
}

class _FastingDurationScreenState extends State<FastingDurationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeIn;

  static const durations = [6, 8, 12];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeIn = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fastingProv = context.read<FastingProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EnhancedHeader(
            title: "Durée du jeûne",
            trailingIcon: Icons.timer_rounded,
            currentStep: 1,
            totalSteps: 3,
            onBack: () => Navigator.pop(context),
          ),

          Expanded(
            child: FadeTransition(
              opacity: _fadeIn,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ScreenTitleSection(
                      title: "Combien de temps\ndevez-vous jeûner ?",
                      subtitle: "Sélectionnez la durée recommandée par votre médecin.",
                    ),
                    const SizedBox(height: 28),

                    ...durations.map((hrs) => _DurationTile(
                      hours: hrs,
                      onTap: () {
                        fastingProv.setFastingHours(hrs);
                        Navigator.push(
                          context,
                          EnhancedPageRoute(child: const FastingResultScreen()),
                        );
                      },
                    )),

                    _DurationTile(
                      hours: -1,
                      label: "Personnalisé...",
                      icon: Icons.tune_rounded,
                      onTap: () {
                        fastingProv.setFastingHours(8);
                        Navigator.push(
                          context,
                          EnhancedPageRoute(child: const FastingResultScreen()),
                        );
                      },
                    ),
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

class _DurationTile extends StatefulWidget {
  final int hours;
  final String? label;
  final IconData? icon;
  final VoidCallback onTap;

  const _DurationTile({
    required this.hours,
    this.label,
    this.icon,
    required this.onTap,
  });

  @override
  State<_DurationTile> createState() => _DurationTileState();
}

class _DurationTileState extends State<_DurationTile> {
  bool _pressed = false;

  Color get _accentColor {
    if (widget.hours <= 6) return AppColors.teal;
    if (widget.hours <= 8) return AppColors.primary;
    if (widget.hours <= 12) return AppColors.accent;
    return AppColors.orange;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: _pressed ? _accentColor.withOpacity(0.3) : AppColors.border,
              width: 1.5,
            ),
            boxShadow: _pressed ? AppShadows.soft(_accentColor) : AppShadows.card,
          ),
          child: Row(
            children: [
              TintedIcon(
                icon: widget.icon ?? Icons.schedule_rounded,
                color: _accentColor,
                size: 52,
                iconSize: 26,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.label ?? "${widget.hours} heures",
                      style: AppTextStyles.cardTitle,
                    ),
                    if (widget.hours > 0) ...[
                      const SizedBox(height: 3),
                      Text(
                        "Jeûne de ${widget.hours}h avant l'intervention",
                        style: AppTextStyles.cardSubtitle,
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: AppColors.textHint, size: 24),
            ],
          ),
        ),
      ),
    );
  }
}
