import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';

class OnboardingPage3 extends StatelessWidget {
  const OnboardingPage3({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: SvgPicture.asset(
                "assets/images/medicine_hqqg.svg",
              ),
            ),
          ),
          const SizedBox(height: 40),

          Text(
            "Suivez votre santé",
            textAlign: TextAlign.center,
            style: AppTextStyles.screenTitle.copyWith(fontSize: 28),
          ),

          const SizedBox(height: 50),




        ],
      ),
    );
  }
}
