import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';
import 'package:SurgeryPrepa/features/auth/presentation/providers/auth_provider.dart';
import 'package:SurgeryPrepa/features/fasting/presentation/views/upload_instructions_screen.dart';
import 'package:SurgeryPrepa/features/medication/presentation/views/add_med_search.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


class TopHeader extends StatefulWidget {
  const TopHeader({super.key});

  @override
  State<TopHeader> createState() => _TopHeaderState();
}

class _TopHeaderState extends State<TopHeader> {
  /// Extract initials from user name
  String _getNameInitials(String name) {
    final parts = name.split(' ');
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppGradients.primaryHeader,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(AppRadius.header),
          bottomRight: Radius.circular(AppRadius.header),
        ),
        boxShadow: AppShadows.header,
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Top row with avatar, name, and action buttons
            Row(
              children: [
                /// User Avatar with Initials
                Builder(builder: (context) {
                  final auth = context.watch<AuthProvider>();
                  final user = auth.user;
                  final displayName = (user is Map && user['name'] != null) ? user['name'].toString() : 'Invité';
                  final initials = _getNameInitials(displayName);
                  
                  return Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withOpacity(0.95),
                          Colors.white.withOpacity(0.8),
                        ],
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withOpacity(0.4),
                        width: 2,
                      ),
                      boxShadow: AppShadows.card,
                    ),
                    child: Center(
                      child: Text(
                        initials,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDeep,
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(width: 14),

                /// User Name and Greeting
                Expanded(
                  child: Builder(builder: (context) {
                    final auth = context.watch<AuthProvider>();
                    final user = auth.user;
                    final displayName = (user is Map && user['name'] != null) ? user['name'].toString() : 'Invité';
                    
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Bon retour,',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: Colors.white70,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        Text(
                          displayName,
                          style: AppTextStyles.cardTitle.copyWith(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    );
                  }),
                ),

                /// Action Buttons — Glassmorphism
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.18),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      /// Notification Button
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(
                          Icons.notifications_outlined,
                          color: Colors.white,
                          size: 22,
                        ),
                        tooltip: 'Notifications',
                      ),
                      
                      /// Add Button
                      IconButton(
                        onPressed: () {
                          _showAddMenu(context);
                        },
                        icon: const Icon(
                          Icons.add_circle_outline,
                          color: Colors.white,
                          size: 22,
                        ),
                        tooltip: 'Ajouter',
                      ),

                      /// Logout Button
                      IconButton(
                        onPressed: () async {
                          try {
                            final auth = context.read<AuthProvider>();
                            await auth.logout();
                          } catch (_) {}
                          Navigator.pushReplacementNamed(context, '/login');
                        },
                        icon: const Icon(
                          Icons.logout,
                          color: Colors.white,
                          size: 20,
                        ),
                        tooltip: 'Déconnexion',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

void _showAddMenu(BuildContext context) {
  showModalBottomSheet(
    context: context,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
    ),
    builder: (context) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              "Ajouter",
              style: AppTextStyles.screenTitle.copyWith(fontSize: 22),
            ),

            const SizedBox(height: 20),

            _buildMenuItem(
              icon: Icons.medication,
              color: AppColors.primaryMedium,
              text: "Ajouter un médicament",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddMedicationSearchScreen()),
                );
              },
            ),

            _buildMenuItem(
              icon: Icons.timer,
              color: AppColors.orange,
              text: "Ajouter un temps de jeûne",
              onTap: () {
                  Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const UploadInstructionsScreen()),
                );
              },
            ),

            _buildMenuItem(
              icon: Icons.integration_instructions,
              color: AppColors.green,
              text: "Autres instructions",
              onTap: () {
                Navigator.pop(context);
              },
            ),

            
          ],
        ),
      );
    },
  );
}

Widget _buildMenuItem({
  required IconData icon,
  required Color color,
  required String text,
  required VoidCallback onTap,
}) {
  return InkWell(
    borderRadius: BorderRadius.circular(AppRadius.sm),
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          TintedIcon(icon: icon, color: color, size: 48, iconSize: 26),
          const SizedBox(width: 16),
          Text(
            text,
            style: AppTextStyles.body.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    ),
  );
}
