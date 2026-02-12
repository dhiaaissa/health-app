import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';
import 'package:SurgeryPrepa/features/auth/presentation/providers/auth_provider.dart';
import 'package:SurgeryPrepa/features/auth/presentation/widgets/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool _rememberMe = false;
  late SharedPreferences _prefs;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    ));
    _animController.forward();
    _loadSavedCredentials();
  }

  /// Load saved credentials if "remember me" was checked
  Future<void> _loadSavedCredentials() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      final savedEmail = _prefs.getString('saved_email') ?? '';
      final savedPassword = _prefs.getString('saved_password') ?? '';
      final wasRemembered = _prefs.getBool('remember_me') ?? false;

      setState(() {
        emailController.text = savedEmail;
        passwordController.text = savedPassword;
        _rememberMe = wasRemembered;
      });
    } catch (e) {
      debugPrint('Error loading saved credentials: $e');
    }
  }

  /// Save credentials if "remember me" is checked
  Future<void> _saveCredentials() async {
    try {
      if (_rememberMe) {
        await _prefs.setString('saved_email', emailController.text.trim());
        await _prefs.setString('saved_password', passwordController.text);
        await _prefs.setBool('remember_me', true);
        debugPrint('✅ Credentials saved');
      } else {
        // Clear saved credentials if unchecked
        await _prefs.remove('saved_email');
        await _prefs.remove('saved_password');
        await _prefs.setBool('remember_me', false);
        debugPrint('✅ Credentials cleared');
      }
    } catch (e) {
      debugPrint('Error saving credentials: $e');
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _onLoginPressed() async {
    final auth = context.read<AuthProvider>();
    final payload = {
      'email': emailController.text.trim(),
      'password': passwordController.text,
    };
    final success = await auth.login(payload);
    
    // Save credentials if login successful and remember me is checked
    if (success) {
      await _saveCredentials();
    }
    
    if (!mounted) return;
    if (success) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      final msg = 'Échec de la connexion';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Gradient Header ──────────────────────────────
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 40,
                bottom: 40,
                left: 24,
                right: 24,
              ),
              decoration: const BoxDecoration(
                gradient: AppGradients.primaryHeader,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(AppRadius.header),
                  bottomRight: Radius.circular(AppRadius.header),
                ),
                boxShadow: AppShadows.header,
              ),
              child: Column(
                children: [
                  // Hospital icon with glassmorphism circle
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.15),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.25),
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.local_hospital_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Bon retour',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Connectez-vous pour gérer vos médicaments et vos plans de santé.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.7),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            // ── Form Section with fade+slide animation ───────
            FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Email field
                      CustomTextField(
                        label: "E-mail",
                        controller: emailController,
                      ),
                      const SizedBox(height: 20),

                      // Password field
                      CustomTextField(
                        label: "Mot de passe",
                        controller: passwordController,
                        obscure: true,
                      ),

                      const SizedBox(height: 16),

                      // Remember Me Checkbox in a subtle card
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius:
                              BorderRadius.circular(AppRadius.sm),
                          border: Border.all(color: AppColors.borderLight),
                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.cardShadow,
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Checkbox(
                              value: _rememberMe,
                              onChanged: (value) {
                                setState(() {
                                  _rememberMe = value ?? false;
                                });
                              },
                              activeColor: AppColors.primaryMedium,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                'Se souvenir de moi',
                                style: AppTextStyles.cardSubtitle.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Login button
                      EnhancedButton(
                        label: auth.loading
                            ? 'Connexion en cours...'
                            : 'S\'identifier',
                        onTap: auth.loading ? null : _onLoginPressed,
                        isLoading: auth.loading,
                      ),

                      const SizedBox(height: 24),

                      // Register link
                      Center(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(context, "/register");
                          },
                          child: Text.rich(
                            TextSpan(
                              text: "Vous n'avez pas de compte ? ",
                              style: AppTextStyles.cardSubtitle.copyWith(
                                color: AppColors.textTertiary,
                                fontSize: 15,
                              ),
                              children: [
                                TextSpan(
                                  text: "S'inscrire",
                                  style: TextStyle(
                                    color: AppColors.primaryMedium,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                    decoration: TextDecoration.underline,
                                    decorationColor: AppColors.primaryMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
