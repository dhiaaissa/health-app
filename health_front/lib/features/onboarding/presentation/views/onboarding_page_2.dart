import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';

class OnboardingPage2 extends StatelessWidget {
  const OnboardingPage2({super.key});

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
                "assets/images/undraw_reminders_ll1x.svg",
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 30),

          Text(
            "Configurer des rappels intelligents",
            textAlign: TextAlign.center,
            style: AppTextStyles.screenTitle.copyWith(fontSize: 28),
          ),

          const SizedBox(height: 50),


        ],
      ),
    );
  }
}
