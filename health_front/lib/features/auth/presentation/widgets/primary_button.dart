import 'package:flutter/material.dart';
import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';

class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;

  const PrimaryButton({
    super.key,
    required this.text,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return EnhancedButton(
      label: text,
      onTap: onPressed,
      gradient: AppGradients.primaryButton,
    );
  }
}
