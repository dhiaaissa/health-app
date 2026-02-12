import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:SurgeryPrepa/features/auth/presentation/providers/auth_provider.dart';
import 'package:SurgeryPrepa/features/chat/presentation/providers/chat_message_provider.dart';
import 'package:SurgeryPrepa/features/chat/presentation/providers/conversation_provider.dart';
import 'package:SurgeryPrepa/features/chat/presentation/widgets/message_bubble.dart';
import 'package:SurgeryPrepa/features/chat/presentation/widgets/typing_indicator.dart';
import 'package:SurgeryPrepa/features/chat/presentation/widgets/chat_input.dart';
import 'package:SurgeryPrepa/features/chat/presentation/widgets/online_status_badge.dart';
import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';

class ChatScreen extends StatefulWidget {
  final String conversationId;

  const ChatScreen({super.key, required this.conversationId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _initChat();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    context.read<ChatMessageProvider>().clearChat();
    super.dispose();
  }

  Future<void> _initChat() async {
    final authProvider = context.read<AuthProvider>();
    final currentUserId = authProvider.user?['_id']?.toString() ?? '';

    await context.read<ChatMessageProvider>().initChat(
          conversationId: widget.conversationId,
          currentUserId: currentUserId,
        );

    // Mark conversation as read
    context
        .read<ConversationProvider>()
        .markConversationAsRead(widget.conversationId);

    // Scroll to bottom after messages load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreMessages();
    }
  }

  Future<void> _loadMoreMessages() async {
    if (_isLoadingMore) return;

    final provider = context.read<ChatMessageProvider>();
    if (!provider.hasMore || provider.loadingMore) return;

    setState(() => _isLoadingMore = true);
    await provider.fetchMessages(loadMore: true);
    setState(() => _isLoadingMore = false);
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _onSendMessage(String content) {
    context.read<ChatMessageProvider>().sendMessage(content);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final chatProvider = context.watch<ChatMessageProvider>();
    final conversationProvider = context.watch<ConversationProvider>();
    
    final currentUserId = authProvider.user?['_id']?.toString() ?? '';
    final conversation = chatProvider.currentConversation;
    final otherUser = conversation?.getOtherParticipant(currentUserId);
    final isOnline = otherUser != null
        ? conversationProvider.isUserOnline(otherUser.id)
        : false;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Gradient header
          Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + AppSpacing.sm,
              left: AppSpacing.sm,
              right: AppSpacing.lg,
              bottom: AppSpacing.lg,
            ),
            decoration: const BoxDecoration(
              gradient: AppGradients.primaryHeader,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(AppRadius.header),
                bottomRight: Radius.circular(AppRadius.header),
              ),
              boxShadow: AppShadows.header,
            ),
            child: Row(
              children: [
                // Back button
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                // User info
                if (otherUser != null) ...[
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.white.withOpacity(0.2),
                        child: Text(
                          otherUser.name.isNotEmpty
                              ? otherUser.name[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: OnlineStatusBadge(isOnline: isOnline),
                      ),
                    ],
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          otherUser.name,
                          style: AppTextStyles.headerTitle.copyWith(fontSize: 17),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isOnline ? 'En ligne' : 'Hors ligne',
                          style: TextStyle(
                            fontSize: 12,
                            color: isOnline
                                ? Colors.greenAccent.shade100
                                : Colors.white.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else
                  Expanded(
                    child: Text('Discussion', style: AppTextStyles.headerTitle),
                  ),
              ],
            ),
          ),
          // Chat body
          Expanded(
            child: chatProvider.loading
                ? Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primaryMedium,
                      ),
                    ),
                  )
                : chatProvider.error != null
                    ? Center(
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
                              'Erreur lors du chargement des messages',
                              style: AppTextStyles.cardTitle,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            SizedBox(
                              width: 160,
                              child: EnhancedButton(
                                label: 'Réessayer',
                                icon: Icons.refresh_rounded,
                                onTap: _initChat,
                              ),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        children: [
                          Expanded(
                            child: chatProvider.messages.isEmpty
                                ? Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        TintedIcon(
                                          icon: Icons.chat_bubble_outline_rounded,
                                          color: AppColors.primaryLight,
                                          size: 80,
                                          iconSize: 44,
                                        ),
                                        const SizedBox(height: AppSpacing.lg),
                                        Text(
                                          'Aucun message pour le moment',
                                          style: AppTextStyles.sectionHeader,
                                        ),
                                        const SizedBox(height: AppSpacing.sm),
                                        Text(
                                          'Commencez la conversation !',
                                          style: AppTextStyles.body,
                                        ),
                                      ],
                                    ),
                                  )
                                : ListView.builder(
                                    controller: _scrollController,
                                    reverse: true,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: AppSpacing.lg,
                                    ),
                                    itemCount: chatProvider.messages.length +
                                        (chatProvider.isTyping ? 1 : 0) +
                                        (chatProvider.loadingMore ? 1 : 0),
                                    itemBuilder: (context, index) {
                                      // Show loading indicator at top
                                      if (chatProvider.loadingMore && index == chatProvider.messages.length + (chatProvider.isTyping ? 1 : 0)) {
                                        return Center(
                                          child: Padding(
                                            padding: const EdgeInsets.all(AppSpacing.lg),
                                            child: CircularProgressIndicator(
                                              valueColor: AlwaysStoppedAnimation<Color>(
                                                AppColors.primaryMedium,
                                              ),
                                            ),
                                          ),
                                        );
                                      }

                                      // Show typing indicator
                                      if (chatProvider.isTyping && index == 0) {
                                        return TypingIndicator(
                                          userName: chatProvider.typingUserName ?? 'Utilisateur',
                                        );
                                      }

                                      // Adjust index for typing indicator
                                      final messageIndex = chatProvider.isTyping ? index - 1 : index;
                                      final message = chatProvider.messages[messageIndex];
                                      final isSentByMe = message.senderId == currentUserId;

                                      // Check if we should show avatar
                                      final showAvatar = messageIndex == chatProvider.messages.length - 1 ||
                                          chatProvider.messages[messageIndex + 1].senderId != message.senderId;

                                      return MessageBubble(
                                        message: message,
                                        isSentByMe: isSentByMe,
                                        showAvatar: showAvatar,
                                        senderName: message.sender?.name ?? otherUser?.name,
                                      );
                                    },
                                  ),
                          ),
                          ChatInput(
                            onSendMessage: _onSendMessage,
                            onTypingStart: () {
                              chatProvider.startTyping();
                            },
                            onTypingStop: () {
                              chatProvider.stopTyping();
                            },
                          ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}
