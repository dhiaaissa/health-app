import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';
import 'package:SurgeryPrepa/features/auth/presentation/providers/auth_provider.dart';
import 'edit_profile_screen.dart';
import 'settings_screen.dart';
import 'change_password_screen.dart';
import 'verification_screen.dart';

class ManageScreen extends StatelessWidget {
  const ManageScreen({super.key});

  String _getNameInitials(String name) {
    if (name.isEmpty || name == 'User') return '?';
    final parts = name.trim().split(' ');
    if (parts.length == 1) {
      return parts[0][0].toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;

    // Extract user data safely (user is dynamic Map)
    final name = (user is Map) ? (user['name'] ?? 'Utilisateur') : 'Utilisateur';
    final profileImage = (user is Map) ? user['profileImage'] : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: user == null
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryMedium),
              ),
            )
          : Column(
              children: [
                /// Gradient Profile Header
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: AppGradients.primaryHeader,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(AppRadius.header),
                      bottomRight: Radius.circular(AppRadius.header),
                    ),
                    boxShadow: AppShadows.header,
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.xxxl),
                      child: Column(
                        children: [
                          /// Top row with icon
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                                ),
                                child: const Icon(Icons.person_outline_rounded, color: Colors.white, size: 22),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Mon profil', style: AppTextStyles.headerTitle),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Gérez votre compte et vos paramètres',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.8),
                                        fontSize: 12,
                                        letterSpacing: 0.1,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xxl),

                          /// Profile Avatar with Initials
                          Container(
                            width: 90,
                            height: 90,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withOpacity(0.95),
                                  Colors.white.withOpacity(0.85),
                                ],
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primaryDeep.withOpacity(0.3),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                _getNameInitials(name),
                                style: const TextStyle(
                                  fontSize: 38,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '@${name.toLowerCase().replaceAll(' ', '')}',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withOpacity(0.75),
                              letterSpacing: 0.1,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),

                          /// Edit Profile Button
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                EnhancedPageRoute(child: const EditProfileScreen()),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(AppRadius.sm),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.edit_outlined, color: AppColors.primary, size: 18),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Modifier le profil',
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                /// Scrollable Menu Items
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xxl, AppSpacing.lg, AppSpacing.lg),
                    child: Column(
                      children: [
                        EnhancedTile(
                          icon: Icons.verified_user_rounded,
                          iconColor: AppColors.teal,
                          label: 'VÉRIFICATION',
                          value: 'Vérifiez votre identité',
                          onTap: () {
                            Navigator.push(
                              context,
                              EnhancedPageRoute(child: const VerificationScreen()),
                            );
                          },
                          trailing: Icon(Icons.check_circle_rounded, color: AppColors.green, size: 22),
                        ),
                        EnhancedTile(
                          icon: Icons.settings_rounded,
                          iconColor: AppColors.primaryMedium,
                          label: 'PARAMÈTRES',
                          value: 'Préférences et notifications',
                          onTap: () {
                            Navigator.push(
                              context,
                              EnhancedPageRoute(child: const SettingsScreen()),
                            );
                          },
                        ),
                        EnhancedTile(
                          icon: Icons.lock_rounded,
                          iconColor: AppColors.accent,
                          label: 'MOT DE PASSE',
                          value: 'Mettez à jour votre sécurité',
                          onTap: () {
                            Navigator.push(
                              context,
                              EnhancedPageRoute(child: const ChangePasswordScreen()),
                            );
                          },
                        ),
                        const SizedBox(height: AppSpacing.xl),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
