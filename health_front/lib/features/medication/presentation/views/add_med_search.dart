import 'dart:async';
import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';
import 'package:SurgeryPrepa/features/medication/data/medication_api.dart';
import 'package:SurgeryPrepa/features/medication/presentation/views/med_form_screen.dart';
import 'package:flutter/material.dart';

class AddMedicationSearchScreen extends StatefulWidget {
  const AddMedicationSearchScreen({super.key});

  @override
  State<AddMedicationSearchScreen> createState() =>
      _AddMedicationSearchScreenState();
}

class _AddMedicationSearchScreenState extends State<AddMedicationSearchScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController searchCtrl = TextEditingController();
  final MedicationApi api = MedicationApi();

  List<String> medicationResults = [];
  bool isLoading = false;

  Timer? _debounce;

  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    searchCtrl.addListener(_onSearchChanged);

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutCubic,
    ));
    _fadeController.forward();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    searchCtrl.removeListener(_onSearchChanged);
    searchCtrl.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  /// --- Debounced search ---
  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 400), () async {
      final query = searchCtrl.text.trim();

      if (query.isEmpty) {
        setState(() => medicationResults = []);
        return;
      }

      setState(() => isLoading = true);

      final results = await api.searchMedication(query);

      setState(() {
        medicationResults = results;
        isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(), // dismiss keyboard
      child: Scaffold(
        backgroundColor: AppColors.background,
        resizeToAvoidBottomInset: true,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ╔══════════ Enhanced Header ══════════╗
            EnhancedHeader(
              title: 'Ajouter un médicament',
              trailingIcon: Icons.medication_rounded,
              currentStep: 0,
              totalSteps: 4,
              onBack: () => Navigator.pop(context),
            ),

            // ╔══════════ Scrollable body ══════════╗
            Expanded(
              child: CustomScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xxl),
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: SlideTransition(
                          position: _slideAnimation,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TintedIcon(
                                  icon: Icons.medication_rounded,
                                  color: AppColors.primaryMedium,
                                  size: 52,
                                  iconSize: 28,
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                Text(
                                  'Quel médicament souhaitez-vous ajouter ?',
                                  style: AppTextStyles.screenTitle,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  'Recherchez par nom de médicament',
                                  style: AppTextStyles.screenSubtitle,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ╔══════════ Frosted Search Bar ══════════╗
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: AppSpacing.lg,
                        right: AppSpacing.lg,
                        top: AppSpacing.xxl,
                        bottom: AppSpacing.lg,
                      ),
                      child: FrostedSearchBar(
                        controller: searchCtrl,
                        hint: 'Rechercher des médicaments...',
                        autofocus: true,
                        onClear: () {
                          setState(() => medicationResults = []);
                        },
                      ),
                    ),
                  ),

                  // ╔══════════ Results / Loading / Empty ══════════╗
                  if (isLoading)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 36,
                              height: 36,
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.primaryMedium),
                                strokeWidth: 3,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Text(
                              'Recherche en cours...',
                              style: AppTextStyles.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (medicationResults.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TintedIcon(
                              icon: searchCtrl.text.isEmpty
                                  ? Icons.search_rounded
                                  : Icons.medication_outlined,
                              color: AppColors.textHint,
                              size: 80,
                              iconSize: 40,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Text(
                              searchCtrl.text.isEmpty
                                  ? 'Commencez à taper pour rechercher'
                                  : 'Aucun médicament trouvé',
                              style: AppTextStyles.body.copyWith(
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (_, i) {
                          final med = medicationResults[i];
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.lg),
                            child: _StaggeredResultItem(
                              index: i,
                              child: EnhancedCard(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    EnhancedPageRoute(
                                      child: MedicationFormScreen(
                                          medName: med),
                                    ),
                                  );
                                },
                                accentColor: AppColors.primaryMedium,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.lg,
                                    vertical: 14),
                                child: Row(
                                  children: [
                                    TintedIcon(
                                      icon: Icons.medication_outlined,
                                      color: AppColors.primaryMedium,
                                      size: 42,
                                      iconSize: 22,
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: Text(
                                        med,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.cardTitle,
                                      ),
                                    ),
                                    Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      color: AppColors.textHint,
                                      size: 16,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                        childCount: medicationResults.length,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Staggered entrance animation for each search result item
class _StaggeredResultItem extends StatefulWidget {
  final int index;
  final Widget child;

  const _StaggeredResultItem({
    required this.index,
    required this.child,
  });

  @override
  State<_StaggeredResultItem> createState() => _StaggeredResultItemState();
}

class _StaggeredResultItemState extends State<_StaggeredResultItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    Future.delayed(Duration(milliseconds: 50 * widget.index), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}
