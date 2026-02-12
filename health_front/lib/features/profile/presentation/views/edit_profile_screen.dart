import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';
import 'package:SurgeryPrepa/features/auth/presentation/providers/auth_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _bioController;
  late TextEditingController _specializationController;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user as Map<String, dynamic>? ?? {};
    final name = user['name'] as String? ?? '';
    final email = user['email'] as String? ?? '';
    final role = user['role'] as String? ?? 'patient';
    
    String phoneNumber = '';
    String address = '';
    String bio = '';
    String specialization = '';
    
    if (role == 'patient') {
      final patientInfo = user['patientInfo'] as Map<String, dynamic>? ?? {};
      phoneNumber = patientInfo['phoneNumber'] as String? ?? '';
      address = patientInfo['address'] as String? ?? '';
    } else if (role == 'doctor') {
      final doctorInfo = user['doctorInfo'] as Map<String, dynamic>? ?? {};
      phoneNumber = doctorInfo['phoneNumber'] as String? ?? '';
      bio = doctorInfo['bio'] as String? ?? '';
      specialization = doctorInfo['specialization'] as String? ?? '';
    }
    
    _nameController = TextEditingController(text: name);
    _emailController = TextEditingController(text: email);
    _phoneController = TextEditingController(text: phoneNumber);
    _addressController = TextEditingController(text: address);
    _bioController = TextEditingController(text: bio);
    _specializationController = TextEditingController(text: specialization);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _bioController.dispose();
    _specializationController.dispose();
    super.dispose();
  }

  String _getNameInitials(String name) {
    if (name.isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length == 1) {
      return parts[0][0].toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  InputDecoration _buildInputDecoration({
    required String hint,
    required IconData icon,
    bool enabled = true,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 14),
      prefixIcon: Icon(icon, color: enabled ? AppColors.primaryMedium : AppColors.textTertiary, size: 22),
      filled: true,
      fillColor: enabled ? AppColors.surface : AppColors.surfaceVariant,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: const BorderSide(color: AppColors.border, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: const BorderSide(color: AppColors.primaryMedium, width: 2),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: BorderSide(color: AppColors.red, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: BorderSide(color: AppColors.red, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = context.read<AuthProvider>();
      final user = authProvider.user as Map<String, dynamic>? ?? {};
      final role = user['role'] as String? ?? 'patient';

      Map<String, dynamic> updateData = {
        'name': _nameController.text.trim(),
      };

      // Add role-specific data
      if (role == 'patient') {
        updateData['patientInfo'] = {
          'phoneNumber': _phoneController.text.trim(),
          'address': _addressController.text.trim(),
        };
      } else if (role == 'doctor') {
        updateData['doctorInfo'] = {
          'phoneNumber': _phoneController.text.trim(),
          'bio': _bioController.text.trim(),
          'specialization': _specializationController.text.trim(),
        };
      }

      try {
        final success = await authProvider.updateProfile(updateData);
        if (mounted) {
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Profil mis à jour avec succès !'),
                backgroundColor: AppColors.green,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
              ),
            );
            Navigator.pop(context);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Erreur : ${authProvider.error}'),
                backgroundColor: AppColors.red,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur : ${e.toString()}'),
              backgroundColor: AppColors.red,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user as Map<String, dynamic>? ?? {};
    final role = user['role'] as String? ?? 'patient';
    final isPatient = role == 'patient';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          EnhancedHeader(
            title: 'Modifier le profil',
            trailingIcon: Icons.edit_rounded,
            currentStep: 0,
            totalSteps: 0,
            onBack: () => Navigator.pop(context),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xxl, AppSpacing.lg, AppSpacing.lg),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile Avatar Section
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.primarySurface,
                                  AppColors.surface,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.primaryLight.withOpacity(0.3), width: 3),
                              boxShadow: AppShadows.card,
                            ),
                            child: Center(
                              child: Text(
                                _getNameInitials(_nameController.text),
                                style: const TextStyle(
                                  fontSize: 42,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          TextButton.icon(
                            onPressed: () {
                              // TODO: Implement image picker
                            },
                            icon: const Icon(Icons.camera_alt_rounded, color: AppColors.primaryMedium, size: 20),
                            label: const Text(
                              'Changer la photo',
                              style: TextStyle(color: AppColors.primaryMedium, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxxl),

                    // Name Field
                    Text('Nom complet', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: AppSpacing.sm),
                    TextFormField(
                      controller: _nameController,
                      style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500, fontSize: 15),
                      decoration: _buildInputDecoration(hint: 'Entrez votre nom complet', icon: Icons.person_outline_rounded),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer votre nom';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Email Field (Read-only)
                    Text('Email', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: AppSpacing.sm),
                    TextFormField(
                      controller: _emailController,
                      enabled: false,
                      style: const TextStyle(color: AppColors.textTertiary, fontWeight: FontWeight.w500, fontSize: 15),
                      decoration: _buildInputDecoration(hint: '', icon: Icons.email_outlined, enabled: false),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Phone Number Field
                    Text('Numéro de téléphone', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: AppSpacing.sm),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500, fontSize: 15),
                      decoration: _buildInputDecoration(hint: 'Entrez votre numéro de téléphone', icon: Icons.phone_outlined),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Patient-specific Fields
                    if (isPatient) ...[
                      Text('Adresse', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary)),
                      const SizedBox(height: AppSpacing.sm),
                      TextFormField(
                        controller: _addressController,
                        maxLines: 2,
                        style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500, fontSize: 15),
                        decoration: _buildInputDecoration(hint: 'Entrez votre adresse', icon: Icons.location_on_outlined),
                      ),
                    ] else ...[
                      // Doctor-specific Fields
                      Text('Spécialisation', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary)),
                      const SizedBox(height: AppSpacing.sm),
                      TextFormField(
                        controller: _specializationController,
                        style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500, fontSize: 15),
                        decoration: _buildInputDecoration(hint: 'Entrez votre spécialisation', icon: Icons.badge_outlined),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Text('Bio', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary)),
                      const SizedBox(height: AppSpacing.sm),
                      TextFormField(
                        controller: _bioController,
                        maxLines: 3,
                        style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500, fontSize: 15),
                        decoration: _buildInputDecoration(hint: 'Parlez-nous de vous', icon: Icons.description_outlined),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xxxl),

                    // Save Button
                    EnhancedButton(
                      label: 'Enregistrer les modifications',
                      icon: Icons.check_circle_outline_rounded,
                      isLoading: authProvider.loading,
                      onTap: authProvider.loading ? null : () => _saveProfile(),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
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
