import 'package:flutter/material.dart';
import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  bool _emailVerified = true;
  bool _phoneVerified = false;
  bool _identityVerified = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          EnhancedHeader(
            title: 'Vérification',
            trailingIcon: Icons.verified_user_rounded,
            currentStep: 0,
            totalSteps: 0,
            onBack: () => Navigator.pop(context),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xxl, AppSpacing.lg, AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info Card
                  AccentInfoCard(
                    accentColor: AppColors.primaryMedium,
                    icon: Icons.info_rounded,
                    title: 'Vérification requise',
                    subtitle: 'Complétez votre vérification pour débloquer toutes les fonctionnalités.',
                  ),
                  const SizedBox(height: AppSpacing.xxxl),

                  // Email Verification
                  _buildVerificationItem(
                    icon: Icons.email_rounded,
                    title: 'Vérification de l\'email',
                    subtitle: 'Vérifiez votre adresse email',
                    status: 'Vérifié',
                    isVerified: _emailVerified,
                    onTap: _emailVerified
                        ? null
                        : () {
                            _showVerificationDialog(context, 'Email Verification');
                          },
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Phone Verification
                  _buildVerificationItem(
                    icon: Icons.phone_rounded,
                    title: 'Vérification du téléphone',
                    subtitle: 'Vérifiez votre numéro de téléphone',
                    status: _phoneVerified ? 'Vérifié' : 'Non vérifié',
                    isVerified: _phoneVerified,
                    onTap: _phoneVerified
                        ? null
                        : () {
                            _showVerificationDialog(context, 'Phone Verification');
                          },
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Identity Verification (for doctors)
                  _buildVerificationItem(
                    icon: Icons.verified_user_rounded,
                    title: 'Vérification d\'identité',
                    subtitle: 'Vérifiez votre identité pour le badge de docteur',
                    status:
                        _identityVerified ? 'Vérifié' : 'Non vérifié',
                    isVerified: _identityVerified,
                    onTap: _identityVerified
                        ? null
                        : () {
                            _showVerificationDialog(context, 'Identity Verification');
                          },
                  ),
                  const SizedBox(height: AppSpacing.xxxl),

                  // Verification Score
                  EnhancedCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            TintedIcon(
                              icon: Icons.shield_rounded,
                              color: _getVerificationScore() >= 0.7 ? AppColors.green : AppColors.amber,
                              size: 44,
                              iconSize: 22,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Score de vérification', style: AppTextStyles.cardTitle),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${(_getVerificationScore() * 100).toStringAsFixed(0)}% Terminé',
                                    style: AppTextStyles.cardSubtitle,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.xs),
                          child: LinearProgressIndicator(
                            value: _getVerificationScore(),
                            minHeight: 8,
                            backgroundColor: AppColors.border,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _getVerificationScore() >= 0.7
                                  ? AppColors.green
                                  : AppColors.amber,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _getVerificationScore() {
    int verified = 0;
    if (_emailVerified) verified++;
    if (_phoneVerified) verified++;
    if (_identityVerified) verified++;
    return verified / 3;
  }

  Widget _buildVerificationItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required String status,
    required bool isVerified,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isVerified ? AppColors.green.withOpacity(0.3) : AppColors.border,
            width: 1.5,
          ),
          boxShadow: AppShadows.card,
        ),
        child: Row(
          children: [
            TintedIcon(
              icon: icon,
              color: isVerified ? AppColors.green : AppColors.textTertiary,
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.cardTitle),
                  const SizedBox(height: 4),
                  Text(subtitle, style: AppTextStyles.cardSubtitle),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isVerified ? AppColors.green.withOpacity(0.1) : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppRadius.xs),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isVerified ? AppColors.green : AppColors.textTertiary,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (isVerified)
              const Icon(Icons.check_circle_rounded, color: AppColors.green, size: 24)
            else
              const Icon(Icons.chevron_right_rounded, color: AppColors.textHint, size: 24),
          ],
        ),
      ),
    );
  }

  void _showVerificationDialog(BuildContext context, String type) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        title: Text(type, style: AppTextStyles.cardTitle.copyWith(fontSize: 18)),
        content: Text(
          'Un code de vérification a été envoyé à votre contact enregistré.',
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler', style: TextStyle(color: AppColors.textTertiary, fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                if (type == 'Vérification de l\'email') {
                  _emailVerified = true;
                } else if (type == 'Vérification du téléphone') {
                  _phoneVerified = true;
                } else if (type == 'Vérification d\'identité') {
                  _identityVerified = true;
                }
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
            ),
            child: const Text('Vérifier maintenant'),
          ),
        ],
      ),
    );
  }
}
