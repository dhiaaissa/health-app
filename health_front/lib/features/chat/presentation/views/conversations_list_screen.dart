import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:SurgeryPrepa/features/auth/presentation/providers/auth_provider.dart';
import 'package:SurgeryPrepa/features/chat/presentation/providers/conversation_provider.dart';
import 'package:SurgeryPrepa/features/chat/presentation/widgets/conversation_tile.dart';
import 'package:SurgeryPrepa/features/chat/presentation/views/chat_screen.dart';
import 'package:SurgeryPrepa/features/chat/presentation/views/user_selection_screen.dart';
import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';

class ConversationsListScreen extends StatefulWidget {
  const ConversationsListScreen({super.key});

  @override
  State<ConversationsListScreen> createState() =>
      _ConversationsListScreenState();
}

class _ConversationsListScreenState extends State<ConversationsListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ConversationProvider>().fetchConversations();
    });
  }

  void _onSearchChanged() {
    context.read<ConversationProvider>().setSearchQuery(_searchController.text);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    await context.read<ConversationProvider>().fetchConversations();
  }

  void _navigateToChat(String conversationId) {
    Navigator.push(
      context,
      EnhancedPageRoute(
        child: ChatScreen(conversationId: conversationId),
      ),
    );
  }

  void _navigateToUserSelection() {
    Navigator.push(
      context,
      EnhancedPageRoute(
        child: const UserSelectionScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final conversationProvider = context.watch<ConversationProvider>();
    final currentUserId = authProvider.user?['_id']?.toString() ?? '';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Gradient header
          EnhancedHeader(
            title: 'Messages',
            trailingIcon: Icons.chat_bubble_outline_rounded,
            totalSteps: 0,
          ),
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm,
            ),
            child: FrostedSearchBar(
              controller: _searchController,
              hint: 'Rechercher des conversations...',
              onClear: () {
                conversationProvider.clearSearch();
              },
            ),
          ),
          // Content
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primaryMedium,
              onRefresh: _onRefresh,
              child: conversationProvider.loading
                  ? Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.primaryMedium,
                        ),
                      ),
                    )
                  : conversationProvider.error != null
                      ? _buildErrorState()
                      : conversationProvider.conversations.isEmpty
                          ? _buildEmptyState(conversationProvider)
                          : _buildConversationList(
                              conversationProvider, currentUserId),
            ),
          ),
        ],
      ),
      floatingActionButton: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.primaryButton,
          shape: BoxShape.circle,
          boxShadow: AppShadows.button,
        ),
        child: FloatingActionButton(
          onPressed: _navigateToUserSelection,
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.add_rounded, color: Colors.white),
        ),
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
            size: 80,
            iconSize: 44,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Erreur lors du chargement des conversations',
            style: AppTextStyles.cardTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Veuillez réessayer',
            style: AppTextStyles.cardSubtitle,
          ),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            width: 180,
            child: EnhancedButton(
              label: 'Réessayer',
              icon: Icons.refresh_rounded,
              onTap: _onRefresh,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ConversationProvider conversationProvider) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TintedIcon(
              icon: Icons.chat_bubble_outline_rounded,
              color: AppColors.primaryMedium,
              size: 100,
              iconSize: 56,
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              conversationProvider.searchQuery.isNotEmpty
                  ? 'Aucune conversation trouvée'
                  : 'Aucune conversation pour le moment',
              style: AppTextStyles.sectionHeader,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              conversationProvider.searchQuery.isNotEmpty
                  ? 'Essayez un autre terme de recherche'
                  : 'Commencez à discuter avec un médecin',
              style: AppTextStyles.body,
            ),
            if (conversationProvider.searchQuery.isEmpty) ...[
              const SizedBox(height: AppSpacing.xxxl),
              SizedBox(
                width: 240,
                child: EnhancedButton(
                  label: 'Nouvelle conversation',
                  icon: Icons.add_circle_outline_rounded,
                  onTap: _navigateToUserSelection,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildConversationList(
      ConversationProvider conversationProvider, String currentUserId) {
    return ListView.builder(
      itemCount: conversationProvider.conversations.length,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      itemBuilder: (context, index) {
        final conversation = conversationProvider.conversations[index];
        final otherUser = conversation.getOtherParticipant(currentUserId);
        final isOnline = conversationProvider.isUserOnline(otherUser.id);

        return ConversationTile(
          conversation: conversation,
          currentUserId: currentUserId,
          isOnline: isOnline,
          onTap: () => _navigateToChat(conversation.id),
        );
      },
    );
  }
}
