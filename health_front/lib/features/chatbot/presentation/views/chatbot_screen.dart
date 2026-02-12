import 'package:SurgeryPrepa/features/chatbot/presentation/widgets/message_bubble.dart';
import 'package:SurgeryPrepa/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chatbot_provider.dart';
import '../view_models/chat_view_model.dart';
import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final ScrollController _scrollController = ScrollController();

  /// Extract initials from user name
  String _getNameInitials(String name) {
    final parts = name.split(' ');
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ChatbotProvider(),
      child: Builder(
        builder: (context) {
          final provider = context.watch<ChatbotProvider>();
          final vm = ChatViewModel(provider);

          // Scroll to bottom when messages change
          if (provider.messages.isNotEmpty) {
            _scrollToBottom();
          }

          // Show error snackbar if there's an error
          if (provider.lastError != null && provider.lastError!.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              final msg = provider.lastError!;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(msg)),
              );
            });
          }

          return Scaffold(
            backgroundColor: AppColors.background,
            body: Column(
              children: [
                // Gradient header
                Container(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + AppSpacing.sm,
                    left: AppSpacing.lg,
                    right: AppSpacing.lg,
                    bottom: AppSpacing.xl,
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
                      /// Health Assistant Icon
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.2),
                          ),
                        ),
                        child: const Icon(
                          Icons.support_agent_outlined,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),

                      /// Title and Subtitle
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Assistant Santé',
                              style: AppTextStyles.headerTitle,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Posez des questions sur la santé et le bien-être',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),

                      /// Status Indicator
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.green.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Colors.greenAccent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'En ligne',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Messages area
                Expanded(
                  child: provider.messages.isEmpty
                      ? Center(
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TintedIcon(
                                  icon: Icons.chat_bubble_outline_rounded,
                                  color: AppColors.primaryMedium,
                                  size: 100,
                                  iconSize: 56,
                                ),
                                const SizedBox(height: AppSpacing.xl),
                                Text(
                                  'Commencer une conversation',
                                  style: AppTextStyles.sectionHeader,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.xxxl,
                                  ),
                                  child: Text(
                                    'Posez-moi des questions sur la santé, les médicaments,\nla nutrition et le bien-être',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.body.copyWith(height: 1.5),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          itemCount: provider.messages.length,
                          itemBuilder: (_, i) {
                            final msg = provider.messages[i];
                            final isUser = msg["role"] == "user";
                            return MessageBubble(
                              text: msg["text"] ?? '',
                              isUser: isUser,
                            );
                          },
                        ),
                ),

                // Loading indicator
                if (provider.isLoading)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.primaryMedium,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'L\'assistant écrit...',
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),

                // Input area
                SafeArea(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border(
                        top: BorderSide(color: AppColors.border, width: 1),
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                        border: Border.all(color: AppColors.border),
                        boxShadow: AppShadows.card,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: vm.input,
                              textInputAction: TextInputAction.send,
                              onSubmitted: (_) => vm.send(),
                              decoration: InputDecoration(
                                hintText: "Posez une question sur la santé...",
                                hintStyle: TextStyle(
                                  color: AppColors.textHint,
                                  fontSize: 15,
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.md,
                                ),
                              ),
                            ),
                          ),
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(AppRadius.xl),
                              onTap: provider.isLoading ? null : vm.send,
                              child: Container(
                                padding: const EdgeInsets.all(AppSpacing.sm),
                                decoration: BoxDecoration(
                                  gradient: provider.isLoading
                                      ? null
                                      : AppGradients.primaryButton,
                                  color: provider.isLoading
                                      ? AppColors.border
                                      : null,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.send_rounded,
                                  color: provider.isLoading
                                      ? AppColors.textTertiary
                                      : Colors.white,
                                  size: 20,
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
          );
        },
      ),
    );
  }
}
