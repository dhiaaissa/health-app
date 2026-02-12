import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';

class EmptySchedule extends StatelessWidget {
  const EmptySchedule({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: AppSpacing.xxxl,
      ),
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.xxl),

          SvgPicture.asset(
            "assets/images/undraw_healthy-lifestyle_8zpg.svg",
            height: 180,
          ),

          const SizedBox(height: 25),

          Text(
            "Surveillez votre calendrier de médicaments",
            style: AppTextStyles.sectionHeader,
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: AppSpacing.sm),

          Text(
            "Consultez votre emploi du temps et marquez vos médicaments pris",
            textAlign: TextAlign.center,
            style: AppTextStyles.body,
          ),

          const SizedBox(height: AppSpacing.xxxl),

          SizedBox(
            width: 220,
            child: EnhancedButton(
              label: "Ajouter un médicament",
              icon: Icons.add_rounded,
              onTap: () {
                Navigator.pushNamed(context, "/home");
              },
            ),
          ),
        ],
      ),
    );
  }
}
