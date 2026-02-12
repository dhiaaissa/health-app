import 'package:flutter/material.dart';
import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;
  bool _locationEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          EnhancedHeader(
            title: 'Paramètres',
            trailingIcon: Icons.settings_rounded,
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
                  // Notifications Section
                  Text('Notifications', style: AppTextStyles.sectionHeader),
                  const SizedBox(height: AppSpacing.md),
                  _buildSettingItem(
                    icon: Icons.notifications_rounded,
                    title: 'Activer les notifications',
                    subtitle: 'Recevez des rappels de rendez-vous et de médicaments',
                    value: _notificationsEnabled,
                    onChanged: (value) {
                      setState(() => _notificationsEnabled = value);
                    },
                  ),

                  const SectionDivider(label: 'APPARENCE'),

                  _buildSettingItem(
                    icon: Icons.dark_mode_rounded,
                    title: 'Mode sombre',
                    subtitle: 'Changer le thème de l\'application en sombre',
                    value: _darkModeEnabled,
                    onChanged: (value) {
                      setState(() => _darkModeEnabled = value);
                    },
                  ),

                  const SectionDivider(label: 'CONFIDENTIALITÉ'),

                  _buildSettingItem(
                    icon: Icons.location_on_rounded,
                    title: 'Partager la localisation',
                    subtitle: 'Autoriser l\'application à accéder à votre localisation',
                    value: _locationEnabled,
                    onChanged: (value) {
                      setState(() => _locationEnabled = value);
                    },
                  ),

                  const SectionDivider(label: 'À PROPOS'),

                  EnhancedTile(
                    icon: Icons.info_rounded,
                    iconColor: AppColors.primaryMedium,
                    label: 'VERSION',
                    value: '1.0.0',
                    onTap: () {},
                    trailing: const SizedBox.shrink(),
                  ),
                  EnhancedTile(
                    icon: Icons.privacy_tip_rounded,
                    iconColor: AppColors.teal,
                    label: 'CONFIDENTIALITÉ',
                    value: 'Politique de confidentialité',
                    onTap: () {},
                  ),
                  EnhancedTile(
                    icon: Icons.description_rounded,
                    iconColor: AppColors.accent,
                    label: 'CONDITIONS',
                    value: 'Termes et Conditions',
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border, width: 1.5),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          TintedIcon(icon: icon, color: AppColors.primaryMedium),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.cardTitle),
                const SizedBox(height: 4),
                Text(subtitle, style: AppTextStyles.cardSubtitle),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
            activeTrackColor: AppColors.primaryLight,
            inactiveThumbColor: AppColors.textTertiary,
            inactiveTrackColor: AppColors.border,
          ),
        ],
      ),
    );
  }
}
