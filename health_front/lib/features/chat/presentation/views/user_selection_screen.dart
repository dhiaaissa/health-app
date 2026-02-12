import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:SurgeryPrepa/features/auth/presentation/providers/auth_provider.dart';
import 'package:SurgeryPrepa/features/chat/presentation/providers/conversation_provider.dart';
import 'package:SurgeryPrepa/features/chat/models/user_model.dart';
import 'package:SurgeryPrepa/features/chat/data/chat_repository.dart';
import 'package:SurgeryPrepa/features/chat/presentation/views/chat_screen.dart';
import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';

class UserSelectionScreen extends StatefulWidget {
  const UserSelectionScreen({super.key});

  @override
  State<UserSelectionScreen> createState() => _UserSelectionScreenState();
}

class _UserSelectionScreenState extends State<UserSelectionScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ChatRepository _repository = ChatRepository();
  
  List<ChatUser> _users = [];
  List<ChatUser> _filteredUsers = [];
  bool _loading = false;
  String? _error;
  String? _errorDetails;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _loadUsers();
  }

  void _onSearchChanged() {
    _filterUsers(_searchController.text);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final authProvider = context.read<AuthProvider>();
      final currentUserRole = authProvider.user?['role']?.toString() ?? 'patient';

      // Patients see doctors, doctors see patients
      final targetRole = currentUserRole == 'patient' ? 'doctor' : 'patient';

      _users = await _repository.getUsers(role: targetRole);
      _filteredUsers = _users;
    } catch (e, st) {
      // Capture error and stack trace for debugging
      _error = e.toString();
      _errorDetails = st.toString();
      debugPrint('[UserSelection] Error loading users: $e');
      debugPrint('[UserSelection] Stack trace: $st');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _filterUsers(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredUsers = _users;
      } else {
        _filteredUsers = _users.where((user) {
          final nameLower = user.name.toLowerCase();
          final emailLower = user.email.toLowerCase();
          final queryLower = query.toLowerCase();
          
          return nameLower.contains(queryLower) || emailLower.contains(queryLower);
        }).toList();
      }
    });
  }

  Future<void> _selectUser(ChatUser user) async {
    final conversationProvider = context.read<ConversationProvider>();

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryMedium),
        ),
      ),
    );

    try {
      final conversation = await conversationProvider.createConversation(user.id);

      if (!mounted) return;

      // Close loading dialog
      Navigator.pop(context);

      if (conversation != null) {
        // Navigate to chat screen
        Navigator.pushReplacement(
          context,
          EnhancedPageRoute(
            child: ChatScreen(conversationId: conversation.id),
          ),
        );
      } else {
        // Show error
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Échec de la création de la conversation'),
            backgroundColor: AppColors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      
      // Close loading dialog
      Navigator.pop(context);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $e'),
          backgroundColor: AppColors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final currentUserRole = authProvider.user?['role']?.toString() ?? 'patient';
    final targetRole = currentUserRole == 'patient' ? 'Médecins' : 'Patients';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Gradient header
          EnhancedHeader(
            title: 'Sélectionner $targetRole',
            trailingIcon: Icons.people_outline_rounded,
            totalSteps: 0,
            onBack: () => Navigator.pop(context),
          ),
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm,
            ),
            child: FrostedSearchBar(
              controller: _searchController,
              hint: 'Rechercher par nom ou e-mail...',
              onClear: () => _filterUsers(''),
            ),
          ),
          // Content
          Expanded(
            child: _loading
                ? Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primaryMedium,
                      ),
                    ),
                  )
                : _error != null
                    ? _buildErrorState()
                    : _filteredUsers.isEmpty
                        ? _buildEmptyState(targetRole)
                        : _buildUserList(),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TintedIcon(
            icon: Icons.error_outline_rounded,
            color: AppColors.red,
            size: 64,
            iconSize: 36,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Erreur lors du chargement des utilisateurs',
            style: AppTextStyles.cardTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: 160,
            child: EnhancedButton(
              label: 'Réessayer',
              icon: Icons.refresh_rounded,
              onTap: _loadUsers,
            ),
          ),
          if (_errorDetails != null) ...[
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Détails de l\'erreur'),
                    content: SingleChildScrollView(
                      child: Text(_errorDetails ?? 'No details'),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Fermer'),
                      ),
                    ],
                  ),
                );
              },
              child: Text(
                'Détails',
                style: TextStyle(color: AppColors.primaryMedium),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState(String targetRole) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TintedIcon(
            icon: Icons.people_outline_rounded,
            color: AppColors.primaryLight,
            size: 80,
            iconSize: 44,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            _searchController.text.isNotEmpty
                ? 'Aucun utilisateur trouvé'
                : 'Aucun $targetRole disponible',
            style: AppTextStyles.sectionHeader,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            _searchController.text.isNotEmpty
                ? 'Essayez un autre terme de recherche'
                : 'Revenez plus tard',
            style: AppTextStyles.body,
          ),
        ],
      ),
    );
  }

  Widget _buildUserList() {
    return ListView.builder(
      itemCount: _filteredUsers.length,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      itemBuilder: (context, index) {
        final user = _filteredUsers[index];
        
        return EnhancedCard(
          onTap: () => _selectUser(user),
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.primarySurface,
                child: Text(
                  user.name.isNotEmpty
                      ? user.name[0].toUpperCase()
                      : '?',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: AppTextStyles.cardTitle,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      user.email,
                      style: AppTextStyles.cardSubtitle,
                    ),
                    if (user.doctorInfo?.specialization != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primarySurface,
                          borderRadius: BorderRadius.circular(AppRadius.xs),
                        ),
                        child: Text(
                          user.doctorInfo!.specialization!,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: AppColors.textTertiary,
              ),
            ],
          ),
        );
      },
    );
  }
}
