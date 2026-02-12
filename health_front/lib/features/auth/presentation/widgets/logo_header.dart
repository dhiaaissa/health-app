import 'package:flutter/material.dart';
import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';

class LogoHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const LogoHeader({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TintedIcon(
          icon: Icons.local_hospital_rounded,
          color: AppColors.primaryMedium,
          size: 80,
          iconSize: 42,
        ),
        const SizedBox(height: 20),
        Text(
          title,
          style: AppTextStyles.screenTitle,
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            subtitle,
            style: AppTextStyles.screenSubtitle,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
